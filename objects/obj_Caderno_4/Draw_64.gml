/// Evento Desenhar GUI - caderno (fases 2 a 5)
// ARQUIVO COMPARTILHADO: este Draw e identico em obj_Caderno_1..4.
// Os textos de cada fase ficam no Create de cada objeto.

var _gw = display_get_gui_width();
var _gh = display_get_gui_height();

var _w = min(820, _gw - 40);
var _h = min(500, _gh - 40);

var _x = (_gw - _w) / 2;
var _y = (_gh - _h) / 2;

var _tab_y = _y + 20;
var _tab_h = 54;
var _tab_gap = 8;
var _tab_margin = 28;
var _tab_w = (_w - 2 * _tab_margin - (total_abas - 1) * _tab_gap) / total_abas;

var _page_x = _x + 28;
var _page_y = _y + 88;
var _page_w = (_w - 56) / 2;
var _page_h = _h - 108;

var _right_x = _page_x + _page_w + 4;
var _fonte_anterior = draw_get_font();
draw_set_font(fonte_caderno);
draw_set_halign(fa_left);
draw_set_valign(fa_top);

// --------------------------------------------------
// 1. FUNDO E MOLDURA
// --------------------------------------------------

draw_set_alpha(1);
draw_set_color(cor_fundo);
draw_rectangle(0, 0, _gw, _gh, false);

draw_set_color(c_black);
draw_rectangle(_x + 6, _y + 7, _x + _w + 6, _y + _h + 7, false);

draw_set_color(cor_borda);
draw_rectangle(_x, _y, _x + _w, _y + _h, false);

draw_set_color(make_color_rgb(21, 29, 48));
draw_rectangle(_x + 4, _y + 4, _x + _w - 4, _y + _h - 4, false);

draw_set_color(cor_madeira);
draw_rectangle(_page_x - 7, _page_y - 7, _page_x + _page_w * 2 + 18, _page_y + _page_h + 7, false);
draw_set_color(cor_detalhe);
draw_rectangle(_page_x - 7, _page_y - 7, _page_x + _page_w * 2 + 18, _page_y + _page_h + 7, true);

// Paginas
draw_set_color(cor_papel);
draw_rectangle(_page_x, _page_y, _page_x + _page_w, _page_y + _page_h, false);
draw_rectangle(_right_x, _page_y, _right_x + _page_w, _page_y + _page_h, false);

draw_set_color(make_color_rgb(158, 118, 70));
draw_rectangle(_page_x, _page_y, _page_x + _page_w, _page_y + _page_h, true);
draw_rectangle(_right_x, _page_y, _right_x + _page_w, _page_y + _page_h, true);

// Lombada
draw_set_color(make_color_rgb(121, 70, 48));
draw_rectangle(_page_x + _page_w - 3, _page_y, _right_x + 3, _page_y + _page_h, false);
draw_set_color(cor_detalhe);
draw_line(_page_x + _page_w, _page_y + 8, _page_x + _page_w, _page_y + _page_h - 8);

// --------------------------------------------------
// 2. ABAS
// --------------------------------------------------

var _nomes_abas = ["EVIDENCIAS", "FERRAMENTAS", "CATALOGO", "GLOSSARIO"];

for (var i = 0; i < total_abas; i++)
{
    var _tx = _x + _tab_margin + i * (_tab_w + _tab_gap);
    var _ativa = (aba_atual == i);

    draw_set_color(c_black);
    draw_rectangle(_tx + 3, _tab_y + 4, _tx + _tab_w + 3, _tab_y + _tab_h + 4, false);

    draw_set_color(_ativa ? make_color_rgb(45, 65, 94) : cor_aba);
    draw_rectangle(_tx, _tab_y, _tx + _tab_w, _tab_y + _tab_h, false);

    draw_set_color(_ativa ? cor_borda : cor_detalhe);
    draw_rectangle(_tx, _tab_y, _tx + _tab_w, _tab_y + _tab_h, true);

    draw_set_color(c_white);
    draw_text(_tx + 12, _tab_y + 18, _nomes_abas[i]);
}

// Cabecalhos das duas paginas (titulo + linha)
var _titulo_esq = "";
var _titulo_dir = "";

if (aba_atual == 0)
{
    _titulo_esq = "Mapeamento de Evidencias";
    _titulo_dir = titulo_fase;
}
else if (aba_atual == 1)
{
    var _pag = ferramentas_paginas[ferramentas_pagina];
    _titulo_esq = _pag.titulo_esq;
    _titulo_dir = _pag.titulo_dir;
}
else if (aba_atual == 2)
{
    _titulo_esq = "Catalogo de Ameacas";
    _titulo_dir = "Como se proteger";
}
else
{
    _titulo_esq = "Glossario";
    _titulo_dir = "Termos da Fase " + string(numero_fase);
}

draw_set_color(cor_texto);
draw_text(_page_x + 25, _page_y + 23, _titulo_esq);
draw_text(_right_x + 25, _page_y + 23, _titulo_dir);

draw_set_color(make_color_rgb(93, 66, 43));
draw_line(_page_x + 20, _page_y + 57, _page_x + _page_w - 20, _page_y + 57);
draw_line(_right_x + 20, _page_y + 57, _right_x + _page_w - 20, _page_y + 57);

// --------------------------------------------------
// 3. ABA EVIDENCIAS
// --------------------------------------------------

if (aba_atual == 0)
{
    var _n_ev = array_length(evidencias);

    for (var i = 0; i < _n_ev; i++)
    {
        var _cx = _page_x + 30;
        var _cy = _page_y + 86 + i * evidencia_espaco;

        // Caixa de selecao
        draw_set_color(cor_texto);
        draw_rectangle(_cx, _cy, _cx + 27, _cy + 27, false);
        draw_set_color(c_white);
        draw_rectangle(_cx + 3, _cy + 3, _cx + 24, _cy + 24, false);

        if (evidencias[i])
        {
            draw_set_color(make_color_rgb(34, 48, 62));
            draw_line(_cx + 5, _cy + 5, _cx + 22, _cy + 22);
            draw_line(_cx + 22, _cy + 5, _cx + 5, _cy + 22);
        }

        draw_set_color(cor_texto);
        draw_set_font(fonte_caderno);
        draw_text(_cx + 36, _cy + 4, evidencias_nome[i]);

        // Dica de onde procurar
        if (evidencias_dica[i] != "")
        {
            draw_set_color(cor_secundaria);
            texto_bloco(_cx + 36, _cy + 30, evidencias_dica[i], _page_x + _page_w - 20 - (_cx + 36), "");
        }
    }

    // Observacao geral abaixo da lista
    if (evidencias_nota != "")
    {
        draw_set_color(cor_secundaria);
        texto_bloco(_page_x + 30, _page_y + 86 + _n_ev * evidencia_espaco + 4, evidencias_nota, _page_w - 60, "");
    }

    // Objetivo e roteiro
    desenhar_coluna(_right_x, _page_y + 70, _page_w, roteiro_itens);

    // Botao de confirmacao
    var _bx = _right_x + 24;
    var _by = _page_y + _page_h - 82;
    var _bw = _page_w - 48;
    var _bh = 46;

    var _confirmada = fase_confirmada();
    var _concluida = fase_concluida();
    var _todas = todas_evidencias_marcadas();

    draw_set_color(make_color_rgb(54, 42, 44));
    draw_rectangle(_bx + 3, _by + 3, _bx + _bw + 3, _by + _bh + 3, false);

    draw_set_color(_confirmada ? make_color_rgb(48, 111, 74) : make_color_rgb(117, 67, 70));
    draw_rectangle(_bx, _by, _bx + _bw, _by + _bh, false);

    draw_set_color((_concluida && _todas) ? cor_borda : make_color_rgb(130, 130, 110));
    draw_rectangle(_bx, _by, _bx + _bw, _by + _bh, true);

    var _texto_botao = texto_confirmar;
    if (_confirmada) _texto_botao = texto_confirmado;
    else if (!_concluida) _texto_botao = "Aguardando analise do terminal";
    else if (!_todas) _texto_botao = "Marque todas as evidencias";

    draw_set_color(c_white);
    draw_set_font(fonte_caderno);
    draw_text(_bx + 25, _by + 13, _texto_botao);
}

// --------------------------------------------------
// 4. ABA FERRAMENTAS
// --------------------------------------------------

else if (aba_atual == 1)
{
    var _pag_atual = ferramentas_paginas[ferramentas_pagina];
    desenhar_coluna(_page_x, _page_y + 70, _page_w, _pag_atual.esq);
    desenhar_coluna(_right_x, _page_y + 70, _page_w, _pag_atual.dir);

    var _total_pag = array_length(ferramentas_paginas);

    if (_total_pag > 1)
    {
        // Setas sem pagina naquela direcao ficam apagadas
        var _alpha_prev = (ferramentas_pagina > 0) ? 1 : 0.25;
        var _alpha_next = (ferramentas_pagina < _total_pag - 1) ? 1 : 0.25;

        draw_set_color(make_color_rgb(158, 118, 70));

        // Voltar
        draw_set_alpha(_alpha_prev);
        draw_triangle(
            _right_x + _page_w - 52, _page_y + _page_h - 34,
            _right_x + _page_w - 74, _page_y + _page_h - 22,
            _right_x + _page_w - 52, _page_y + _page_h - 10,
            true
        );
        draw_triangle(
            _right_x + _page_w - 51, _page_y + _page_h - 34,
            _right_x + _page_w - 73, _page_y + _page_h - 22,
            _right_x + _page_w - 51, _page_y + _page_h - 10,
            true
        );

        // Avancar
        draw_set_alpha(_alpha_next);
        draw_triangle(
            _right_x + _page_w - 40, _page_y + _page_h - 34,
            _right_x + _page_w - 18, _page_y + _page_h - 22,
            _right_x + _page_w - 40, _page_y + _page_h - 10,
            true
        );
        draw_triangle(
            _right_x + _page_w - 41, _page_y + _page_h - 34,
            _right_x + _page_w - 19, _page_y + _page_h - 22,
            _right_x + _page_w - 41, _page_y + _page_h - 10,
            true
        );
        draw_set_alpha(1);

        // Pulso ao clicar
        if (nav_anim_prev > 0)
        {
            var _pp = 2 + floor(nav_anim_prev / 2);
            draw_set_alpha(0.7);
            draw_set_color(cor_detalhe);
            draw_triangle(
                _right_x + _page_w - 52 + _pp, _page_y + _page_h - 34 - _pp,
                _right_x + _page_w - 74 - _pp, _page_y + _page_h - 22,
                _right_x + _page_w - 52 + _pp, _page_y + _page_h - 10 + _pp,
                true
            );
            draw_set_alpha(1);
        }

        if (nav_anim_next > 0)
        {
            var _pn = 2 + floor(nav_anim_next / 2);
            draw_set_alpha(0.7);
            draw_set_color(cor_detalhe);
            draw_triangle(
                _right_x + _page_w - 40 - _pn, _page_y + _page_h - 34 - _pn,
                _right_x + _page_w - 18 + _pn, _page_y + _page_h - 22,
                _right_x + _page_w - 40 - _pn, _page_y + _page_h - 10 + _pn,
                true
            );
            draw_set_alpha(1);
        }
    }
}

// --------------------------------------------------
// 5. ABA CATALOGO
// --------------------------------------------------

else if (aba_atual == 2)
{
    desenhar_coluna(_page_x, _page_y + 70, _page_w, catalogo_esq);
    desenhar_coluna(_right_x, _page_y + 70, _page_w, catalogo_dir);
}

// --------------------------------------------------
// 6. ABA GLOSSARIO
// --------------------------------------------------

else
{
    // Cada termo: [nome, definicao, comparacao do dia a dia]
    var _gl = _page_w - 50;
    var _metade = ceil(array_length(glossario_termos) / 2);
    var _gy_esq = _page_y + 70;
    var _gy_dir = _page_y + 70;

    for (var i = 0; i < array_length(glossario_termos); i++)
    {
        var _na_esquerda = (i < _metade);
        var _gx = _na_esquerda ? _page_x + 25 : _right_x + 25;
        var _gy = _na_esquerda ? _gy_esq : _gy_dir;
        var _t = glossario_termos[i];

        draw_set_color(cor_texto);
        _gy = texto_bloco(_gx, _gy, _t[1], _gl, _t[0] + ":");
        draw_set_color(cor_secundaria);
        _gy = texto_bloco(_gx, _gy, _t[2], _gl, "");
        _gy += 12;

        if (_na_esquerda) _gy_esq = _gy;
        else _gy_dir = _gy;
    }
}

// Restaurar configuracoes de desenho
draw_set_alpha(1);
draw_set_color(c_white);
draw_set_font(_fonte_anterior);
