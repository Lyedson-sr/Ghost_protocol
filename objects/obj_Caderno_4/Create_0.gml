/// Evento Criar - caderno da fase 5 (O ARQUIVO EXPOSTO)
// Step e Draw sao compartilhados entre obj_Caderno_1..4.
// Aqui ficam: o incidente da fase, os textos e o BLOCO COMUM no final.

// ==================================================
// DADOS DA FASE
// ==================================================

numero_fase = 5;
titulo_fase = "O ARQUIVO EXPOSTO";

if (!variable_global_exists("incidente_005_concluido")) global.incidente_005_concluido = false;
if (!variable_global_exists("incidente_005_confirmado")) global.incidente_005_confirmado = false;
if (!variable_global_exists("mensagem_final_exibida")) global.mensagem_final_exibida = false;
if (!variable_global_exists("retorno_final_pendente")) global.retorno_final_pendente = false;

fase_concluida  = function() { return global.incidente_005_concluido; };
fase_confirmada = function() { return global.incidente_005_confirmado; };
ao_confirmar    = function()
{
    global.incidente_005_confirmado = true;
    global.mensagem_final_pendente = true;   // dispara a ligacao final
};
ao_desmarcar    = function() { global.incidente_005_confirmado = false; };

texto_confirmar  = "Confirmar Ameaca";
texto_confirmado = "Ameaca Confirmada!";

// ---------- Evidencias ----------
evidencias_nome = ["Arquivo da collection", "Grupo identificado"];
evidencias_dica = [
    "Aparece na listagem detalhada (ls -l).",
    "O grupo que tem permissao de ler o arquivo."
];
evidencias_nota = "\nPista: o relatorio de acessos mostra que o usuario user1 abriu a collection sem ter autorizacao.";

// Itens de coluna: ["box", titulo] ["cmd", comando] ["ex", exemplo]
// ["txt", texto, trecho_em_negrito] ["nota", texto] ["esp", pixels]
roteiro_itens = [
    ["txt", "Objetivo: impedir que usuarios sem autorizacao leiam um arquivo interno.", "Objetivo:"],
    ["esp", 8],
    ["txt", "Roteiro de investigacao", "Roteiro de investigacao"],
    ["txt", "1. Liste os arquivos com ls -l."],
    ["txt", "2. Descubra qual grupo pode ler o arquivo."],
    ["txt", "3. Veja os grupos do usuario suspeito (pista ao lado) com groups."],
    ["txt", "4. Remova o usuario do grupo com gpasswd."],
    ["txt", "5. Confira de novo com groups."]
];

// ---------- Ferramentas ----------
ferramentas_paginas = [
    {
        titulo_esq: "1. Ver permissoes",
        titulo_dir: "2. Ler permissoes",
        esq: [
            ["box", "ls -l - Detalhes"],
            ["cmd", "ls -l"],
            ["esp", 6],
            ["txt", "Mostra os arquivos com permissoes, dono e grupo:"],
            ["cmd", "-rw-r----- 1 ana time x.txt"],
            ["esp", 6],
            ["txt", "ana = dono do arquivo", "ana"],
            ["txt", "time = grupo do arquivo", "time"],
            ["txt", "x.txt = nome do arquivo", "x.txt"]
        ],
        dir: [
            ["box", "Lendo -rw-r-----"],
            ["cmd", "-  rw-   r--   ---"],
            ["esp", 6],
            ["txt", "1o bloco (rw-): o que o DONO pode fazer", "1o bloco"],
            ["txt", "2o bloco (r--): o que o GRUPO pode fazer", "2o bloco"],
            ["txt", "3o bloco (---): o que os OUTROS podem fazer", "3o bloco"],
            ["esp", 10],
            ["nota", "r = ler   w = escrever   x = executar   - = nao pode"]
        ]
    },
    {
        titulo_esq: "3. Ver grupos",
        titulo_dir: "4. Remover acesso",
        esq: [
            ["box", "groups - Ver grupos"],
            ["cmd", "groups usuario"],
            ["ex", "Exemplo: groups ana"],
            ["esp", 10],
            ["txt", "Mostra os grupos de que o usuario faz parte."],
            ["esp", 10],
            ["txt", "Quem esta no grupo do arquivo consegue le-lo, mesmo sem ser o dono."]
        ],
        dir: [
            ["box", "gpasswd -d - Remover"],
            ["cmd", "sudo gpasswd -d usuario grupo"],
            ["ex", "Ex: sudo gpasswd -d ana time"],
            ["esp", 10],
            ["txt", "Remove o usuario do grupo. O sudo executa o comando como administrador."],
            ["esp", 10],
            ["txt", "Depois, use groups de novo para confirmar que deu certo."]
        ]
    }
];

// ---------- Catalogo ----------
catalogo_esq = [
    ["box", "Exposicao de informacoes"],
    ["nota", "(permissoes inadequadas)"],
    ["esp", 10],
    ["txt", "Acontece quando pessoas sem autorizacao conseguem ler arquivos internos porque as permissoes ou os grupos estao configurados errado."],
    ["esp", 10],
    ["txt", "Aqui, usuarios do grupo errado conseguiam ler a collection da API."]
];

catalogo_dir = [
    ["txt", "- De a cada pessoa so o acesso de que ela precisa (menor privilegio)."],
    ["esp", 6],
    ["txt", "- Revise os grupos de acesso com frequencia."],
    ["esp", 6],
    ["txt", "- Remova o acesso de quem nao precisa mais."],
    ["esp", 16],
    ["nota", "Permissoes erradas expoem dados mesmo sem nenhum ataque."]
];

// ---------- Glossario: [nome, definicao (comeca com "nome:"), comparacao] ----------
glossario_termos = [
    ["Permissao", "Permissao: regra que diz quem pode ler (r), escrever (w) ou executar (x) um arquivo.", "Como a lista de quem pode entrar numa sala."],
    ["Dono", "Dono: o usuario a quem o arquivo pertence.", "Como o dono de uma casa."],
    ["Grupo", "Grupo: conjunto de usuarios que compartilham as mesmas permissoes.", "Como os funcionarios de um setor que usam a mesma chave."],
    ["sudo", "sudo: executa um comando como administrador do sistema.", "Como pedir a chave mestra ao gerente."],
    ["Collection", "Collection: arquivo com exemplos de chamadas a uma API, as vezes com senhas e dados internos.", "Como um manual interno do sistema."]
];

// ==================================================
// BLOCO COMUM (manter igual em obj_Caderno_1..4)
// ==================================================

aba_atual = 0;
total_abas = 4;
ferramentas_pagina = 0;
nav_anim_prev = 0;
nav_anim_next = 0;

evidencias = array_create(array_length(evidencias_nome), false);
evidencia_espaco = 64;

cor_fundo = make_color_rgb(10, 14, 27);
cor_borda = make_color_rgb(32, 64, 83);
cor_madeira = make_color_rgb(121, 69, 43);
cor_detalhe = make_color_rgb(213, 180, 100);
cor_papel = make_color_rgb(244, 231, 177);
cor_texto = make_color_rgb(35, 29, 27);
cor_aba = make_color_rgb(24, 39, 59);
cor_comando = make_color_rgb(32, 64, 110);
cor_secundaria = make_color_rgb(110, 78, 50);

// Fontes criadas uma unica vez (globais) para nao acumular a cada abertura.
if (!variable_global_exists("fonte_caderno_titulo"))
{
    global.fonte_caderno_titulo = font_add("Consolas", 16, false, false, 32, 255);
}
if (!variable_global_exists("fonte_caderno_corpo"))
{
    global.fonte_caderno_corpo = font_add("Arial", 12, false, false, 32, 255);
}
if (!variable_global_exists("fonte_caderno_cmd"))
{
    global.fonte_caderno_cmd = font_add("Consolas", 12, false, false, 32, 255);
}
fonte_caderno = global.fonte_caderno_titulo;

todas_evidencias_marcadas = function()
{
    for (var i = 0; i < array_length(evidencias); i++)
    {
        if (!evidencias[i]) return false;
    }
    return true;
};

// Regra do botao de confirmacao: so confirma com a fase concluida no terminal
// e todas as evidencias marcadas. Separada do clique para poder ser testada.
tentar_confirmar = function()
{
    if (fase_concluida() && todas_evidencias_marcadas())
    {
        ao_confirmar();
        return true;
    }
    return false;
};

// Paragrafo com quebra de linha; devolve o Y logo abaixo dele.
// _destaque: trecho inicial desenhado em "negrito" ("" = nenhum).
texto_bloco = function(_tx, _ty, _texto, _largura, _destaque)
{
    draw_set_font(global.fonte_caderno_corpo);
    draw_text_ext(_tx, _ty, _texto, -1, _largura);
    if (_destaque != "")
    {
        draw_text(_tx + 1, _ty, _destaque);
    }
    return _ty + string_height_ext(_texto, -1, _largura);
};

// Linha de comando (fonte monoespacada); devolve o Y abaixo dela.
texto_comando = function(_tx, _ty, _texto)
{
    draw_set_font(global.fonte_caderno_cmd);
    draw_text(_tx, _ty, _texto);
    return _ty + string_height(_texto) + 2;
};

// Faixa de titulo de uma ferramenta/ameaca; devolve o Y abaixo dela.
caixa_titulo = function(_bx, _by, _largura, _texto)
{
    draw_set_color(make_color_rgb(225, 211, 161));
    draw_rectangle(_bx, _by, _bx + _largura, _by + 36, false);
    draw_set_color(cor_texto);
    draw_set_font(fonte_caderno);
    draw_text(_bx + 10, _by + 9, _texto);
    return _by + 48;
};

// Desenha uma lista de itens empilhados numa pagina; devolve o Y final.
desenhar_coluna = function(_px, _py, _pw, _itens)
{
    var _tx = _px + 25;
    var _tl = _pw - 50;
    var _yy = _py;

    for (var i = 0; i < array_length(_itens); i++)
    {
        var _it = _itens[i];
        switch (_it[0])
        {
            case "box":
                _yy = caixa_titulo(_px + 20, _yy, _pw - 40, _it[1]);
                break;
            case "cmd":
                draw_set_color(cor_comando);
                _yy = texto_comando(_tx, _yy, _it[1]);
                break;
            case "ex":
                draw_set_color(cor_secundaria);
                _yy = texto_comando(_tx, _yy, _it[1]);
                break;
            case "txt":
                draw_set_color(cor_texto);
                var _destaque = (array_length(_it) > 2) ? _it[2] : "";
                _yy = texto_bloco(_tx, _yy, _it[1], _tl, _destaque);
                break;
            case "nota":
                draw_set_color(cor_secundaria);
                _yy = texto_bloco(_tx, _yy, _it[1], _tl, "");
                break;
            case "esp":
                _yy += _it[1];
                break;
        }
    }

    draw_set_color(cor_texto);
    draw_set_font(fonte_caderno);
    return _yy;
};
