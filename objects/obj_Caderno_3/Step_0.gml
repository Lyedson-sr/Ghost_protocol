/// Evento Etapa - caderno (fases 2 a 5)
// ARQUIVO COMPARTILHADO: este Step e identico em obj_Caderno_1..4.
// O que muda por fase (incidente, textos) fica no Create de cada objeto.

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

var _mx = device_mouse_x_to_gui(0);
var _my = device_mouse_y_to_gui(0);

// Fechar com ESC
if (keyboard_check_pressed(vk_escape))
{
    // Consome o ESC para o obj_player nao abrir o menu de pausa no mesmo frame.
    keyboard_clear(vk_escape);
    instance_destroy();
    exit;
}

if (mouse_check_button_pressed(mb_left))
{
    // Selecionar aba
    for (var i = 0; i < total_abas; i++)
    {
        var _tx = _x + _tab_margin + i * (_tab_w + _tab_gap);
        if (point_in_rectangle(_mx, _my, _tx, _tab_y, _tx + _tab_w, _tab_y + _tab_h))
        {
            aba_atual = i;
        }
    }

    if (aba_atual == 0)
    {
        // Marcar ou desmarcar evidencias
        for (var i = 0; i < array_length(evidencias); i++)
        {
            var _cx = _page_x + 30;
            var _cy = _page_y + 86 + i * evidencia_espaco;

            if (point_in_rectangle(_mx, _my, _cx, _cy, _cx + 28, _cy + 28))
            {
                evidencias[i] = !evidencias[i];
                ao_desmarcar();
            }
        }

        // Botao de confirmacao
        var _bx = _right_x + 24;
        var _by = _page_y + _page_h - 82;
        var _bw = _page_w - 48;
        var _bh = 46;

        if (point_in_rectangle(_mx, _my, _bx, _by, _bx + _bw, _by + _bh)
            && fase_concluida()
            && todas_evidencias_marcadas())
        {
            ao_confirmar();
        }
    }
    else if (aba_atual == 1)
    {
        var _total_pag = array_length(ferramentas_paginas);
        var _prev_x1 = _right_x + _page_w - 76;
        var _prev_x2 = _right_x + _page_w - 48;
        var _next_x1 = _right_x + _page_w - 44;
        var _next_x2 = _right_x + _page_w - 16;
        var _tri_y1 = _page_y + _page_h - 36;
        var _tri_y2 = _page_y + _page_h - 8;

        // Sem loop: a seta so funciona se houver pagina naquela direcao.
        if (ferramentas_pagina > 0
            && point_in_rectangle(_mx, _my, _prev_x1, _tri_y1, _prev_x2, _tri_y2))
        {
            ferramentas_pagina -= 1;
            nav_anim_prev = 14;
        }
        else if (ferramentas_pagina < _total_pag - 1
            && point_in_rectangle(_mx, _my, _next_x1, _tri_y1, _next_x2, _tri_y2))
        {
            ferramentas_pagina += 1;
            nav_anim_next = 14;
        }
    }
}

if (nav_anim_prev > 0) nav_anim_prev -= 1;
if (nav_anim_next > 0) nav_anim_next -= 1;
