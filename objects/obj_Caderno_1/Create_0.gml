/// Evento Criar - caderno da fase 2 (O SOFTWARE ANTIGO)
// Step e Draw sao compartilhados entre obj_Caderno_1..4.
// Aqui ficam: o incidente da fase, os textos e o BLOCO COMUM no final.

// ==================================================
// DADOS DA FASE
// ==================================================

numero_fase = 2;
titulo_fase = "O SOFTWARE ANTIGO";

if (!variable_global_exists("incidente_002_concluido")) global.incidente_002_concluido = false;
if (!variable_global_exists("incidente_002_confirmado")) global.incidente_002_confirmado = false;

fase_concluida  = function() { return global.incidente_002_concluido; };
fase_confirmada = function() { return global.incidente_002_confirmado; };
ao_confirmar    = function() { global.incidente_002_confirmado = true; };
ao_desmarcar    = function() { global.incidente_002_confirmado = false; };

texto_confirmar  = "Confirmar Ameaca";
texto_confirmado = "Ameaca Confirmada!";

// ---------- Evidencias ----------
evidencias_nome = ["CVE-2016-3115", "CVE-2015-6563", "CVE-2016-10011"];
evidencias_dica = ["", "", ""];
evidencias_nota = "Essas CVEs aparecem no resultado do nmap quando voce roda o script de vulnerabilidades.";

// Itens de coluna: ["box", titulo] ["cmd", comando] ["ex", exemplo]
// ["txt", texto, trecho_em_negrito] ["nota", texto] ["esp", pixels]
roteiro_itens = [
    ["txt", "Objetivo: achar as falhas do servidor antigo.", "Objetivo:"],
    ["esp", 8],
    ["txt", "Roteiro de investigacao", "Roteiro de investigacao"],
    ["txt", "1. Descubra o IP do servidor."],
    ["txt", "2. Veja as versoes dos servicos com o nmap."],
    ["txt", "3. Versao antiga = falhas ja conhecidas (CVEs)."],
    ["txt", "4. Letras espalhadas pela sala formam o nome de um script do nmap que procura CVEs."],
    ["txt", "5. Rode o script e marque as CVEs no caderno."]
];

// ---------- Ferramentas ----------
ferramentas_paginas = [
    {
        titulo_esq: "1. Verificar versoes",
        titulo_dir: "2. Procurar falhas",
        esq: [
            ["box", "Nmap - Scanner de Versao"],
            ["cmd", "nmap -sV IP"],
            ["ex", "Exemplo: nmap -sV 10.0.0.5"],
            ["esp", 10],
            ["txt", "Como ler o resultado:", "Como ler o resultado:"],
            ["cmd", "VERSION programa e versao"],
            ["esp", 6],
            ["txt", "Ex: OpenSSH 6.6 = programa OpenSSH, versao 6.6."],
            ["esp", 10],
            ["txt", "Quanto mais antiga a versao, maior a chance de ter falhas."]
        ],
        dir: [
            ["box", "Nmap - Scripts (NSE)"],
            ["cmd", "nmap -sV --script NOME IP"],
            ["ex", "Ex: nmap -sV --script x 10.0.0.5"],
            ["esp", 10],
            ["txt", "O --script roda um script pronto do nmap. Alguns comparam a versao encontrada com uma lista de falhas conhecidas (CVEs)."],
            ["esp", 10],
            ["txt", "O nome do script esta escondido pela sala."]
        ]
    },
    {
        titulo_esq: "3. Ler o resultado",
        titulo_dir: "4. Anotar",
        esq: [
            ["box", "Resultado do script"],
            ["txt", "Cada linha com CVE e uma falha:"],
            ["cmd", "| CVE-ANO-NUMERO  NOTA"],
            ["ex", "Ex: | CVE-2014-0160  7.5"],
            ["esp", 10],
            ["txt", "A nota vai de 0 a 10: quanto maior, mais grave a falha."],
            ["esp", 10],
            ["txt", "Marque as CVEs encontradas na aba Evidencias."]
        ],
        dir: [
            ["box", "Bloco de notas"],
            ["cmd", "Tecla N"],
            ["txt", "Abre o bloco para anotar pistas."],
            ["esp", 10],
            ["cmd", "notas"],
            ["txt", "Digitado no terminal, mostra o que voce anotou."],
            ["esp", 10],
            ["txt", "Dica: anote cada letra que encontrar pela sala e tente formar uma palavra.", "Dica:"]
        ]
    }
];

// ---------- Catalogo ----------
catalogo_esq = [
    ["box", "Exploracao de CVEs"],
    ["nota", "(falhas conhecidas)"],
    ["esp", 10],
    ["txt", "CVE e um codigo publico que identifica uma falha de seguranca ja conhecida."],
    ["esp", 10],
    ["txt", "Atacantes usam listas de CVEs para invadir sistemas que nao foram atualizados."]
];

catalogo_dir = [
    ["txt", "- Atualize os programas para versoes corrigidas."],
    ["esp", 6],
    ["txt", "- Acompanhe os avisos de seguranca dos fornecedores."],
    ["esp", 6],
    ["txt", "- Saiba quais programas e versoes a empresa usa."],
    ["esp", 16],
    ["nota", "Essa e a medida corretiva deste incidente: atualizar o software e manter o controle continuo das vulnerabilidades."]
];

// ---------- Glossario: [nome, definicao (comeca com "nome:"), comparacao] ----------
glossario_termos = [
    ["Versao", "Versao: o numero da edicao de um programa. Ex: Apache 2.4.7", "Como as edicoes de um livro: as novas corrigem erros das antigas."],
    ["Vulnerabilidade", "Vulnerabilidade: uma falha que permite usar o sistema de um jeito que nao foi planejado.", "Como uma janela com a trava quebrada."],
    ["CVE", "CVE: codigo publico que identifica uma vulnerabilidade conhecida. Ex: CVE-2014-0160", "Como a placa de um carro: cada falha tem a sua."],
    ["Script (NSE)", "Script (NSE): pequeno programa pronto que o nmap executa para fazer uma tarefa automatica.", "Como uma receita: o nmap segue os passos sozinho."]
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
