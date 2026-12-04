/// Evento Criar - caderno da fase 3 (O CAMINHO QUE NAO DEVERIA EXISTIR)
// Step e Draw sao compartilhados entre obj_Caderno_1..4.
// Aqui ficam: o incidente da fase, os textos e o BLOCO COMUM no final.

// ==================================================
// DADOS DA FASE
// ==================================================

numero_fase = 3;
titulo_fase = "O CAMINHO PROIBIDO";

if (!variable_global_exists("incidente_003_concluido")) global.incidente_003_concluido = false;
if (!variable_global_exists("incidente_003_confirmado")) global.incidente_003_confirmado = false;

fase_concluida  = function() { return global.incidente_003_concluido; };
fase_confirmada = function() { return global.incidente_003_confirmado; };
ao_confirmar    = function() { global.incidente_003_confirmado = true; };
ao_desmarcar    = function() { global.incidente_003_confirmado = false; };

texto_confirmar  = "Registrar Evidencias";
texto_confirmado = "Evidencias Registradas!";

// ---------- Evidencias ----------
evidencias_nome = ["URL", "CWE"];
evidencias_dica = [
    "Endereco do arquivo restrito.",
    "O codigo da falha esta no Catalogo."
];
evidencias_nota = "";

// Itens de coluna: ["box", titulo] ["cmd", comando] ["ex", exemplo]
// ["txt", texto, trecho_em_negrito] ["nota", texto] ["esp", pixels]
roteiro_itens = [
    ["txt", "Objetivo: provar que o site entrega arquivos que deveriam ser restritos.", "Objetivo:"],
    ["esp", 8],
    ["txt", "Roteiro de investigacao", "Roteiro de investigacao"],
    ["txt", "1. Procure pistas do projeto web na sala."],
    ["txt", "2. Use o curl para ver o codigo da pagina."],
    ["txt", "3. Veja como a pagina pede os arquivos (procure por file=)."],
    ["txt", "4. Peca um arquivo fora da pasta permitida usando ../"],
    ["txt", "5. Registre a URL e a CWE no caderno."]
];

// ---------- Ferramentas ----------
ferramentas_paginas = [
    {
        titulo_esq: "1. Ver a pagina",
        titulo_dir: "2. Entender a URL",
        esq: [
            ["box", "curl - Ler paginas"],
            ["cmd", "curl URL"],
            ["ex", "Exemplo: curl http://site.com"],
            ["esp", 10],
            ["txt", "Mostra o codigo (HTML) da pagina: o mesmo que o navegador recebe."],
            ["esp", 10],
            ["txt", "Procure os links:", "Procure os links:"],
            ["cmd", "<a href=\"/endereco\">"],
            ["txt", "O href mostra para onde cada link leva."]
        ],
        dir: [
            ["box", "Partes de uma URL"],
            ["cmd", "site.com/download?file=a.pdf"],
            ["esp", 10],
            ["txt", "/download = a pagina que entrega arquivos", "/download"],
            ["esp", 6],
            ["txt", "?file=a.pdf = o parametro: diz qual arquivo voce quer", "?file=a.pdf"],
            ["esp", 10],
            ["txt", "Trocando o valor do parametro, voce troca o arquivo pedido."]
        ]
    },
    {
        titulo_esq: "3. Subir de pasta",
        titulo_dir: "4. Anotar",
        esq: [
            ["box", "../ - Pasta de cima"],
            ["cmd", "../arquivo.txt"],
            ["esp", 6],
            ["txt", "Os dois pontos (..) significam \"a pasta de cima\"."],
            ["esp", 6],
            ["txt", "../segredo.txt = o arquivo segredo.txt que esta uma pasta acima."],
            ["esp", 10],
            ["ex", "Ex: curl \"URL?file=../x.txt\""],
            ["txt", "Use aspas em volta da URL quando ela tiver ? ou &."]
        ],
        dir: [
            ["box", "Bloco de notas"],
            ["cmd", "Tecla N"],
            ["txt", "Abre o bloco para anotar pistas."],
            ["esp", 10],
            ["cmd", "notas"],
            ["txt", "Digitado no terminal, mostra o que voce anotou."],
            ["esp", 10],
            ["txt", "Dica: anote os enderecos e nomes de arquivos que aparecerem nas pistas.", "Dica:"]
        ]
    }
];

// ---------- Catalogo ----------
catalogo_esq = [
    ["box", "Path Traversal"],
    ["nota", "(travessia de diretorios)"],
    ["esp", 10],
    ["txt", "Falha em que o site deixa pedir arquivos FORA da pasta permitida, usando ../ no nome do arquivo."],
    ["esp", 10],
    ["txt", "Ex: trocar file=foto.png por file=../segredo.txt"],
    ["esp", 10],
    ["txt", "Codigo da falha: CWE-22", "Codigo da falha:"]
];

catalogo_dir = [
    ["txt", "- Nunca use o nome enviado pelo usuario direto como caminho de arquivo."],
    ["esp", 6],
    ["txt", "- Permita apenas uma lista de arquivos conhecidos."],
    ["esp", 6],
    ["txt", "- Bloqueie ../ e caminhos fora da pasta do site."],
    ["esp", 16],
    ["nota", "Arquivos de configuracao nunca devem ficar acessiveis pelo site."]
];

// ---------- Glossario: [nome, definicao (comeca com "nome:"), comparacao] ----------
glossario_termos = [
    ["URL", "URL: o endereco de uma pagina ou arquivo na internet. Ex: http://site.com/inicio", "Como o endereco completo escrito numa carta."],
    ["Parametro", "Parametro: informacao extra enviada na URL, depois do ?. Ex: ?file=manual.pdf", "Como dizer ao garcom: \"quero o prato numero 3\"."],
    ["..", "..: atalho que significa \"a pasta de cima\".", "Como sair de uma gaveta e abrir a gaveta de cima."],
    ["Servidor web", "Servidor web: computador que guarda e entrega as paginas de um site.", "Como uma biblioteca que entrega o livro que voce pede."],
    ["CWE", "CWE: catalogo que da nome e codigo aos tipos de falha de software. Ex: CWE-22", "Como um dicionario de erros de programacao."]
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
