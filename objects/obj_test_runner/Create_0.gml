/// Evento Criar - obj_test_runner
// Testes funcionais automatizados (caixa-cinza) do Ghost Protocol.
// Como rodar: no menu principal, aperte F9. Ao final, ENTER volta ao menu.
//
// Cada teste e uma lista de PASSOS. Um passo e um array de dados:
//   ["terminal", id, fase]    abre um obj_Terminal ("kali", "pc1"...) com global.incidente_atual = fase
//   ["cmd", texto]            digita o texto e aperta Enter (espera a saida com demora terminar)
//   ["saida", texto]          a saida do ultimo comando contem o texto (ignora maiusculas)
//   ["sem_saida", texto]      a saida do ultimo comando NAO contem o texto
//   ["term", variavel, valor] variavel do terminal tem o valor (ex: "modo", "senha")
//   ["global", nome, valor]   global.nome tem o valor
//   ["set", nome, valor]      muda global.nome
//   ["caderno", objeto]       abre um caderno (obj_Caderno_1..4) e guarda em `cad`
//   ["sala", room]            room_goto
//   ["aguardar_sala", room]   espera a sala trocar
//   ["existe", objeto]        existe ao menos uma instancia do objeto
//   ["esperar", frames]       espera alguns frames
//   ["func", descricao, f]    f() devolve true (passou) ou um texto explicando a falha
//   ["fuzz", n]               digita n comandos aleatorios (semente fixa, reproduzivel)
//
// Testes marcados com `bug` documentam um defeito conhecido: devem FALHAR
// enquanto o defeito existir e PASSAR depois da correcao (teste de regressao).

// Desliga o atalho F9 do menu (ex: na versao entregue aos jogadores).
#macro TESTES_HABILITADOS true

// O runner e persistente; se a sala de testes for revisitada, nao duplica.
if (instance_number(obj_test_runner) > 1)
{
    instance_destroy();
    exit;
}

depth = -20000;
fps_jogo = game_get_speed(gamespeed_fps);
limite_espera = 15 * fps_jogo;   // timeout de qualquer passo que espera algo

estado = "rodando";              // "rodando" ou "fim"
testes = [];
resultados = [];
indice_teste = 0;
indice_passo = 0;
espera = 0;                      // frames gastos no passo atual
teste_iniciado = false;
falha = "";
term = noone;
cad = noone;
inicio_saida = 0;
fuzz_feitos = 0;
scroll = 0;
caminho_relatorio = "";

// Um jogo pausado deixa o obj_player vivo no menu; comecamos de um estado limpo.
with (obj_player) instance_destroy();
audio_stop_all();

anotacoes_backup = variable_global_exists("anotacoes_jogador") ? global.anotacoes_jogador : "";

// ==================================================
// AUXILIARES
// ==================================================

teste = function(_id, _nome, _passos, _bug = "")
{
    array_push(testes, { id: _id, nome: _nome, passos: _passos, bug: _bug });
};

resetar_estado = function()
{
    with (obj_Terminal) instance_destroy();
    with (obj_dialogo) instance_destroy();
    with (obj_Caderno) instance_destroy();
    with (obj_Caderno_1) instance_destroy();
    with (obj_Caderno_2) instance_destroy();
    with (obj_Caderno_3) instance_destroy();
    with (obj_Caderno_4) instance_destroy();

    for (var _n = 1; _n <= 5; _n++)
    {
        variable_global_set("incidente_00" + string(_n) + "_concluido", false);
        variable_global_set("incidente_00" + string(_n) + "_confirmado", false);
    }
    global.incidente_002_pc1_ok = false;
    global.incidente_002_pc2_ok = false;
    global.incidente_002_pc3_ok = false;
    global.term_estado = {};

    global.incidente_atual = 1;
    global.dialogo_aberto = false;
    global.notas_abertas = false;
    global.game_over_ativo = false;
    global.game_over_msg = "";
    global.reset_total_pendente = false;
    global.jogo_pausado = false;
    global.mensagem_final_pendente = false;
    global.mensagem_final_exibida = false;
    global.retorno_final_pendente = false;

    term = noone;
    cad = noone;
};

// Linhas de saida (sem o eco do comando) desde o ultimo ["cmd"].
saida_contem = function(_texto)
{
    if (!instance_exists(term)) return false;
    var _alvo = string_lower(_texto);
    var _linhas = term.linhas;
    for (var i = min(inicio_saida, array_length(_linhas)); i < array_length(_linhas); i++)
    {
        if (_linhas[i].tipo == "cmd") continue;
        if (string_pos(_alvo, string_lower(_linhas[i].texto)) > 0) return true;
    }
    return false;
};

// Digita como o jogador: Enter vai para a senha ou para o executar.
digitar = function(_texto)
{
    inicio_saida = array_length(term.linhas);
    if (term.modo == "senha") term.processar_senha(_texto);
    else term.executar(string_trim(_texto));
};

// Terminal ainda processando? Adianta o relogio para nao esperar segundos reais.
terminal_ocupado = function()
{
    if (!instance_exists(term)) return false;
    if (term.ocupado)
    {
        term.timer = min(term.timer, 1);
        return true;
    }
    return false;
};

fases_concluidas = function()
{
    var _txt = "";
    for (var _n = 1; _n <= 5; _n++)
    {
        if (variable_global_get("incidente_00" + string(_n) + "_concluido")) _txt += " " + string(_n);
    }
    return _txt;
};

// Comandos aleatorios para o fuzz. Sem tokens que concluem fases ou fecham o
// terminal (exit, notas abrir, IPs e URLs das fases, vulners, ismayle).
fuzz_tokens = [
    "nmap", "-sV", "-p", "--script", "ssh", "curl", "ls", "-l", "-la", "cat",
    "readme.txt", "sudo", "poweroff", "gpasswd", "-d", "groups", "root", "admin",
    "http://", "http://exemplo.com", "/download?file=", "../", "../../etc/passwd",
    "'", "\"", "' or '1'='1", "-X", "POST", "ajuda", "help", "192.168.1.99",
    "10.0.0.1", "%00", ";", "&&", "|", "$(whoami)", "ç", "ã", "日本", "@", "?", "="
];
fuzz_letras = "abcdefghijklmnopqrstuvwxyz0123456789-_./:@?=&'\" ";

fuzz_comando = function()
{
    var _sorteio = irandom(49);
    if (_sorteio == 0) return "";
    if (_sorteio == 1)
    {
        var _longo = "";
        repeat (200) _longo += "A";
        return _longo;
    }
    if (_sorteio < 8)
    {
        var _lixo = "";
        repeat (irandom_range(1, 40)) _lixo += string_char_at(fuzz_letras, irandom_range(1, string_length(fuzz_letras)));
        return _lixo;
    }
    var _cmd = "";
    repeat (irandom_range(1, 5))
    {
        _cmd += fuzz_tokens[irandom(array_length(fuzz_tokens) - 1)] + " ";
    }
    return _cmd;
};

// Abre um caderno no estado inicial (Create roda na hora).
abrir_caderno = function(_obj)
{
    with (obj_Caderno_1) instance_destroy();
    with (obj_Caderno_2) instance_destroy();
    with (obj_Caderno_3) instance_destroy();
    with (obj_Caderno_4) instance_destroy();
    cad = instance_create_depth(0, 0, -10000, _obj);
};

// Regras do botao de confirmar, iguais para os 4 cadernos.
testar_caderno = function()
{
    var _n = cad.numero_fase;
    var _conc = "incidente_00" + string(_n) + "_concluido";
    var _conf = "incidente_00" + string(_n) + "_confirmado";

    variable_global_set(_conc, false);
    with (cad) { for (var i = 0; i < array_length(evidencias); i++) evidencias[i] = true; }
    if (cad.tentar_confirmar() || variable_global_get(_conf))
        return "confirmou sem a fase estar concluida no terminal";

    variable_global_set(_conc, true);
    with (cad) { for (var i = 0; i < array_length(evidencias); i++) evidencias[i] = false; evidencias[0] = true; }
    if (array_length(cad.evidencias) > 1 && (cad.tentar_confirmar() || variable_global_get(_conf)))
        return "confirmou com evidencias faltando";

    with (cad) { for (var i = 0; i < array_length(evidencias); i++) evidencias[i] = true; }
    if (!cad.tentar_confirmar() || !variable_global_get(_conf))
        return "nao confirmou com a fase concluida e todas as evidencias marcadas";

    return true;
};

// Passos que simulam: game over -> botao do game over -> START.
passos_reset_por_game_over = function()
{
    return [
        ["sala", Room_Menu], ["aguardar_sala", Room_Menu], ["esperar", 3], ["existe", obj_menu],
        // O botao da tela de game over faz exatamente isso (obj_menu/Step_0).
        ["set", "game_over_ativo", false], ["set", "reset_total_pendente", true],
        ["func", "aciona o START do menu", function() { with (obj_menu) iniciar_jogo(); return true; }],
        ["aguardar_sala", Room1], ["esperar", 5]
    ];
};

concat = function(_a, _b)
{
    var _r = [];
    array_copy(_r, 0, _a, 0, array_length(_a));
    array_copy(_r, array_length(_a), _b, 0, array_length(_b));
    return _r;
};

// ==================================================
// TESTES - caminho feliz (um por fase)
// ==================================================

teste("F1", "Fase 1: nmap, ssh, senha, ls, cat, sudo poweroff", [
    ["terminal", "kali", 1],
    ["cmd", "nmap 192.168.1.20"], ["saida", "22/tcp open  ssh"],
    ["cmd", "ssh operador@192.168.1.20"], ["term", "modo", "senha"],
    ["cmd", "r0b0t-2026"], ["term", "sessao", "ssh"],
    ["cmd", "ls"], ["saida", "README.txt"],
    ["cmd", "cat README.txt"], ["saida", "sudo poweroff"],
    ["cmd", "sudo poweroff"], ["saida", "Ameaca neutralizada"],
    ["global", "incidente_001_concluido", true],
    ["term", "sessao", "local"]
]);

teste("F2", "Fase 2: nmap -sV e script vulners (maiusculas aceitas)", [
    ["terminal", "kali", 2],
    ["cmd", "nmap -sV 192.168.1.50"], ["saida", "OpenSSH 6.6.1p1"],
    ["cmd", "NMAP -sV --script vulners 192.168.1.50"],
    ["saida", "CVE-2016-3115"], ["saida", "CVE-2015-6563"], ["saida", "CVE-2016-10011"],
    ["global", "incidente_002_concluido", true]
]);

teste("F3", "Fase 3: curl na pagina e path traversal", [
    ["terminal", "kali", 3],
    ["cmd", "curl http://internal-files.example.com"], ["saida", "download?file=manual.pdf"],
    ["cmd", "curl \"http://internal-files.example.com/download?file=../config.txt\""], ["saida", "SERVER_CONFIG"],
    ["global", "incidente_003_concluido", true]
]);

teste("F4", "Fase 4: curl no formulario e SQL injection", [
    ["terminal", "kali", 4],
    ["cmd", "curl http://internal/login.php"], ["saida", "name=\"user\""],
    ["cmd", "curl -X POST http://internal/login.php -d \"user=' or '1'='1\" -d \"pass=123\""], ["saida", "Login successful"],
    ["global", "incidente_004_concluido", true]
]);

teste("F5", "Fase 5: ls -l, gpasswd e groups", [
    ["terminal", "kali", 5],
    ["cmd", "ls -l"], ["saida", "api-testers"],
    ["cmd", "sudo gpasswd -d user1 api-testers"], ["saida", "Removing user user1"],
    ["cmd", "groups user1"], ["saida", "user1 : user1"], ["sem_saida", "api-testers"],
    ["global", "incidente_005_concluido", true]
]);

// ==================================================
// TESTES - caminhos negativos (o jogo deve recusar)
// ==================================================

teste("N1", "Senha errada 3 vezes encerra a tentativa de ssh", [
    ["terminal", "kali", 1],
    ["cmd", "ssh operador@192.168.1.20"],
    ["cmd", "senha1"], ["saida", "Permission denied, please try again"],
    ["cmd", "senha2"],
    ["cmd", "senha3"], ["saida", "Permission denied (publickey,password)"],
    ["term", "modo", "normal"], ["term", "sessao", "local"],
    ["global", "incidente_001_concluido", false]
]);

teste("N2", "sudo poweroff fora do servidor nao desliga nada", [
    ["terminal", "kali", 1],
    ["cmd", "sudo poweroff"], ["saida", "sudo: comando invalido"],
    ["term", "servidor20_ligado", true],
    ["global", "incidente_001_concluido", false]
]);

teste("N3", "Fase 2 nao conclui so com nmap -sV (falta o script)", [
    ["terminal", "kali", 2],
    ["cmd", "nmap -sV 192.168.1.50"],
    ["global", "incidente_002_concluido", false]
], "obj_Terminal/Step_0 marca incidente_002_concluido ao imprimir 'Nmap scan report for 192.168.1.50', sem exigir o --script vulners.");

teste("N4", "Script vulners antes do -sV e recusado", [
    ["terminal", "kali", 2],
    ["cmd", "nmap -sV --script vulners 192.168.1.50"],
    ["saida", "Execute primeiro"], ["sem_saida", "CVE-"],
    ["global", "incidente_002_concluido", false]
]);

teste("N5", "Path traversal sem ../ nao entrega o arquivo", [
    ["terminal", "kali", 3],
    ["cmd", "curl http://internal-files.example.com"],
    ["cmd", "curl \"http://internal-files.example.com/download?file=config.txt\""],
    ["saida", "404 Not Found"], ["sem_saida", "SERVER_CONFIG"],
    ["global", "incidente_003_concluido", false]
]);

teste("N6", "Login com usuario comum nao contorna a autenticacao", [
    ["terminal", "kali", 4],
    ["cmd", "curl http://internal/login.php"],
    ["cmd", "curl -X POST http://internal/login.php -d \"user=admin\" -d \"pass=123\""],
    ["sem_saida", "Login successful"],
    ["global", "incidente_004_concluido", false]
]);

teste("N7", "gpasswd antes de ls -l nao remove o usuario", [
    ["terminal", "kali", 5],
    ["cmd", "sudo gpasswd -d user1 api-testers"], ["sem_saida", "Removing user"],
    ["cmd", "ls -l"],
    ["cmd", "groups user1"],
    ["global", "incidente_005_concluido", false]
]);

teste("N8", "groups antes da remocao ainda mostra api-testers", [
    ["terminal", "kali", 5],
    ["cmd", "ls -l"],
    ["cmd", "groups user1"], ["saida", "user1 : user1 api-testers"],
    ["global", "incidente_005_concluido", false]
]);

teste("N9", "Digitar a saida do nmap como comando nao conclui a fase 2", [
    ["terminal", "kali", 2],
    ["cmd", "Nmap scan report for 192.168.1.50"],
    ["global", "incidente_002_concluido", false]
], "obj_Terminal/Create_0 (executar) aceita o texto 'nmap scan report for 192.168.1.50' como comando e conclui a fase 2.");

teste("N10", "Comando desconhecido responde e nao conclui nada", [
    ["terminal", "kali", 1],
    ["cmd", "hackear tudo"], ["saida", "command not found"],
    ["cmd", "ajuda"], ["saida", "Comandos:"],
    ["func", "nenhuma fase concluida", function() { var _f = fases_concluidas(); return (_f == "") ? true : "fases concluidas:" + _f; }]
]);

// ==================================================
// TESTES - sistema de dicas e cadernos
// ==================================================

teste("H1", "A cada 2 erros aparece a proxima dica", [
    ["terminal", "kali", 1],
    ["cmd", "abc"], ["sem_saida", "[DICA"],
    ["cmd", "abc"], ["saida", "[DICA 1/3]"],
    ["cmd", "abc"],
    ["cmd", "abc"], ["saida", "[DICA 2/3]"]
]);

teste("C1", "Caderno fase 2: regras do botao confirmar", [
    ["func", "abre obj_Caderno_1", function() { abrir_caderno(obj_Caderno_1); return true; }],
    ["func", "regras do botao", function() { return testar_caderno(); }]
]);

teste("C2", "Caderno fase 3: regras do botao confirmar", [
    ["func", "abre obj_Caderno_2", function() { abrir_caderno(obj_Caderno_2); return true; }],
    ["func", "regras do botao", function() { return testar_caderno(); }]
]);

teste("C3", "Caderno fase 4: regras do botao confirmar", [
    ["func", "abre obj_Caderno_3", function() { abrir_caderno(obj_Caderno_3); return true; }],
    ["func", "regras do botao", function() { return testar_caderno(); }]
]);

teste("C4", "Caderno fase 5: confirmar dispara a ligacao final", [
    ["func", "abre obj_Caderno_4", function() { abrir_caderno(obj_Caderno_4); return true; }],
    ["func", "regras do botao", function() { return testar_caderno(); }],
    ["global", "mensagem_final_pendente", true]
]);

// ==================================================
// TESTE - fuzz (entradas aleatorias)
// ==================================================

teste("Z1", "300 comandos aleatorios: terminal nao quebra e nada conclui", [
    ["terminal", "kali", 1],
    ["fuzz", 300],
    ["existe", obj_Terminal],
    ["func", "nenhuma fase concluida", function() { var _f = fases_concluidas(); return (_f == "") ? true : "fases concluidas:" + _f; }]
]);

// ==================================================
// TESTES - salas (rodam por ultimo: carregam as fases de verdade)
// ==================================================

teste("R1", "Game over: jogador volta ao ponto inicial", concat([
    ["sala", Room1], ["aguardar_sala", Room1], ["esperar", 5], ["existe", obj_player],
    ["func", "afasta o jogador do spawn", function() { with (obj_player) { x = xstart + 160; y = ystart + 40; } return true; }]
], concat(passos_reset_por_game_over(), [
    ["func", "jogador no spawn", function() {
        var _p = instance_find(obj_player, 0);
        if (_p == noone) return "obj_player nao existe";
        return (_p.x == _p.xstart && _p.y == _p.ystart) ? true
            : "posicao (" + string(_p.x) + ", " + string(_p.y) + "), spawn (" + string(_p.xstart) + ", " + string(_p.ystart) + ")";
    }]
])));

teste("R2", "Game over: todas as fases voltam a nao concluidas", concat([
    ["sala", Room1], ["aguardar_sala", Room1], ["esperar", 5],
    ["func", "marca as 5 fases como concluidas e confirmadas", function() {
        for (var _n = 1; _n <= 5; _n++)
        {
            variable_global_set("incidente_00" + string(_n) + "_concluido", true);
            variable_global_set("incidente_00" + string(_n) + "_confirmado", true);
        }
        return true;
    }]
], concat(passos_reset_por_game_over(), [
    ["func", "nenhuma flag de fase ficou ligada", function() {
        var _restou = "";
        for (var _n = 1; _n <= 5; _n++)
        {
            if (variable_global_get("incidente_00" + string(_n) + "_concluido")) _restou += " 00" + string(_n) + "_concluido";
            if (variable_global_get("incidente_00" + string(_n) + "_confirmado")) _restou += " 00" + string(_n) + "_confirmado";
        }
        return (_restou == "") ? true : "continuam true:" + _restou;
    }]
])), "iniciar_jogo (obj_menu/Create_0) nao zera incidente_003_confirmado nem incidente_004_confirmado.");

teste("R3", "Game over: fase 3 pode ser concluida de novo", concat([
    ["terminal", "kali", 3],
    ["cmd", "curl http://internal-files.example.com"],
    ["cmd", "curl \"http://internal-files.example.com/download?file=../config.txt\""],
    ["global", "incidente_003_concluido", true],
    ["func", "fecha o terminal", function() { with (obj_Terminal) instance_destroy(); term = noone; return true; }],
    ["sala", Room1], ["aguardar_sala", Room1], ["esperar", 5]
], concat(passos_reset_por_game_over(), [
    ["global", "incidente_003_concluido", false],
    ["terminal", "kali", 3],
    ["cmd", "curl http://internal-files.example.com"],
    ["cmd", "curl \"http://internal-files.example.com/download?file=../config.txt\""],
    ["global", "incidente_003_concluido", true]
])), "iniciar_jogo (obj_menu/Create_0) nao limpa global.term_estado: a cadeia da fase continua 'concluida' e o terminal nao conclui de novo.");

teste("S1", "Smoke: as 5 salas carregam com jogador e terminal", [
    ["sala", Room1], ["aguardar_sala", Room1], ["esperar", 5], ["existe", obj_player], ["existe", obj_notebook],
    ["sala", Room2], ["aguardar_sala", Room2], ["esperar", 5], ["existe", obj_player], ["existe", obj_notebook],
    ["sala", Room3], ["aguardar_sala", Room3], ["esperar", 5], ["existe", obj_player], ["existe", obj_notebook],
    ["sala", Room4], ["aguardar_sala", Room4], ["esperar", 5], ["existe", obj_player], ["existe", obj_notebook],
    ["sala", Room5], ["aguardar_sala", Room5], ["esperar", 5], ["existe", obj_player], ["existe", obj_notebook]
]);

// ==================================================
// EXECUCAO DE UM PASSO
// Devolve 1 (concluido), 0 (esperando) ou -1 (falhou, motivo em `falha`).
// ==================================================

executar_passo = function(_p)
{
    switch (_p[0])
    {
        case "terminal":
            with (obj_Terminal) instance_destroy();
            global.incidente_atual = (array_length(_p) > 2) ? _p[2] : 1;
            term = instance_create_depth(0, 0, -10000, obj_Terminal, { terminal_id: _p[1] });
            inicio_saida = array_length(term.linhas);
            return 1;

        case "cmd":
            if (espera == 0)
            {
                if (!instance_exists(term)) { falha = "terminal nao esta aberto"; return -1; }
                digitar(_p[1]);
            }
            return terminal_ocupado() ? 0 : 1;

        case "saida":
            if (saida_contem(_p[1])) return 1;
            falha = "saida nao contem \"" + _p[1] + "\"";
            return -1;

        case "sem_saida":
            if (!saida_contem(_p[1])) return 1;
            falha = "saida contem \"" + _p[1] + "\" e nao deveria";
            return -1;

        case "term":
            if (!instance_exists(term)) { falha = "terminal nao esta aberto"; return -1; }
            var _v = variable_instance_get(term, _p[1]);
            if (_v == _p[2]) return 1;
            falha = "terminal." + _p[1] + " = " + string(_v) + " (esperado " + string(_p[2]) + ")";
            return -1;

        case "global":
            var _g = variable_global_exists(_p[1]) ? variable_global_get(_p[1]) : undefined;
            if (_g == _p[2]) return 1;
            falha = "global." + _p[1] + " = " + string(_g) + " (esperado " + string(_p[2]) + ")";
            return -1;

        case "set":
            variable_global_set(_p[1], _p[2]);
            return 1;

        case "sala":
            if (room != _p[1]) room_goto(_p[1]);   // ja estar na sala nao reinicia a sala
            return 1;

        case "aguardar_sala":
            return (room == _p[1]) ? 1 : 0;

        case "existe":
            if (instance_exists(_p[1])) return 1;
            falha = object_get_name(_p[1]) + " nao existe na sala " + room_get_name(room);
            return -1;

        case "esperar":
            return (espera >= _p[1]) ? 1 : 0;

        case "func":
            var _fn = _p[2];
            var _r = _fn();
            if (!is_string(_r) && _r == true) return 1;
            falha = _p[1] + ": " + (is_string(_r) ? _r : "falhou");
            return -1;

        case "fuzz":
            if (espera == 0) fuzz_feitos = 0;
            if (!instance_exists(term)) { falha = "terminal fechou durante o fuzz (" + string(fuzz_feitos) + " comandos)"; return -1; }
            if (terminal_ocupado()) return 0;
            if (fuzz_feitos >= _p[1]) return 1;
            digitar(fuzz_comando());
            fuzz_feitos++;
            return 0;
    }

    falha = "tipo de passo desconhecido: " + string(_p[0]);
    return -1;
};

registrar_resultado = function(_ok, _msg)
{
    var _t = testes[indice_teste];
    array_push(resultados, { id: _t.id, nome: _t.nome, ok: _ok, msg: _msg, bug: _t.bug });
    show_debug_message("[TESTE] " + (_ok ? "PASSOU " : "FALHOU ") + _t.id + " - " + _t.nome + (_ok ? "" : " -> " + _msg));
    indice_teste++;
    indice_passo = 0;
    espera = 0;
    teste_iniciado = false;
};

salvar_relatorio = function()
{
    var _ok = 0;
    for (var i = 0; i < array_length(resultados); i++) if (resultados[i].ok) _ok++;

    var _f = file_text_open_write("testes_resultado.txt");
    file_text_write_string(_f, "Ghost Protocol - testes funcionais");
    file_text_writeln(_f);
    file_text_write_string(_f, string(_ok) + " de " + string(array_length(resultados)) + " passaram");
    file_text_writeln(_f);
    file_text_writeln(_f);
    for (var i = 0; i < array_length(resultados); i++)
    {
        var _r = resultados[i];
        file_text_write_string(_f, (_r.ok ? "[PASSOU] " : "[FALHOU] ") + _r.id + " - " + _r.nome);
        file_text_writeln(_f);
        if (!_r.ok)
        {
            file_text_write_string(_f, "    motivo: " + _r.msg);
            file_text_writeln(_f);
        }
        if (_r.bug != "")
        {
            file_text_write_string(_f, "    bug conhecido: " + _r.bug);
            file_text_writeln(_f);
        }
    }
    file_text_close(_f);
    caminho_relatorio = game_save_id + "testes_resultado.txt";
    show_debug_message("[TESTE] Relatorio salvo em " + caminho_relatorio);
};

finalizar = function()
{
    // Limpa o que os testes de sala deixaram para o jogo comecar do zero depois.
    with (obj_player) instance_destroy();
    resetar_estado();
    audio_stop_all();
    global.anotacoes_jogador = anotacoes_backup;
    global.intro_ligacao_vista = false;
    global.nivel_ameaca_seguranca = 0;
    global.forcar_reset_timer = true;
    global.sala_retorno_pausa = Room1;
    salvar_relatorio();
    estado = "fim";
    if (room != Room_Testes) room_goto(Room_Testes);
};
