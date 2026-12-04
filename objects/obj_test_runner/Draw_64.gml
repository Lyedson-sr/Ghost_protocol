/// Evento Desenhar GUI - obj_test_runner

var _gw = display_get_gui_width();
var _gh = display_get_gui_height();

draw_set_font(-1);
draw_set_halign(fa_left);
draw_set_valign(fa_top);

// ---------- Durante a execucao: faixa no topo ----------
if (estado != "fim")
{
    var _total = array_length(testes);
    var _atual = (indice_teste < _total)
        ? testes[indice_teste].id + " - " + testes[indice_teste].nome
        : "finalizando...";

    draw_set_alpha(0.85);
    draw_set_color(c_black);
    draw_rectangle(0, 0, _gw, 44, false);
    draw_set_alpha(1);
    draw_set_color(c_yellow);
    draw_text(10, 4, "TESTES AUTOMATIZADOS  " + string(min(indice_teste + 1, _total)) + "/" + string(_total));
    draw_set_color(c_white);
    draw_text(10, 22, _atual);
    exit;
}

// ---------- Resultado final ----------
draw_set_color(make_color_rgb(10, 14, 27));
draw_rectangle(0, 0, _gw, _gh, false);

var _total = array_length(resultados);
var _passou = 0;
var _bugs = 0;
for (var i = 0; i < _total; i++)
{
    if (resultados[i].ok) _passou++;
    else if (resultados[i].bug != "") _bugs++;
}
var _falhou = _total - _passou;

draw_set_color(c_white);
draw_text(16, 10, "TESTES FUNCIONAIS - GHOST PROTOCOL");
draw_set_color(_falhou == 0 ? c_lime : c_orange);
draw_text(16, 28, string(_passou) + " de " + string(_total) + " passaram, " + string(_falhou)
    + " falharam (" + string(_bugs) + " expoem bugs conhecidos).");

// Monta as linhas (resultado + motivo) para poder rolar a lista.
var _linhas = [];
var _cor_ok = make_color_rgb(90, 220, 110);
var _cor_falha = make_color_rgb(240, 90, 90);
var _cor_motivo = make_color_rgb(190, 190, 190);
var _cor_bug = make_color_rgb(240, 170, 60);
for (var i = 0; i < _total; i++)
{
    var _r = resultados[i];
    array_push(_linhas, [(_r.ok ? "[PASSOU] " : "[FALHOU] ") + _r.id + " - " + _r.nome, _r.ok ? _cor_ok : _cor_falha]);
    if (!_r.ok) array_push(_linhas, ["      " + _r.msg, _cor_motivo]);
    if (!_r.ok && _r.bug != "") array_push(_linhas, ["      bug conhecido: " + _r.bug, _cor_bug]);
    if (_r.ok && _r.bug != "") array_push(_linhas, ["      bug conhecido foi corrigido", _cor_ok]);
}

var _lh = string_height("Ag") + 2;
var _topo = 56;
var _base = _gh - 46;
var _visiveis = floor((_base - _topo) / _lh);
scroll = clamp(scroll, 0, max(0, array_length(_linhas) - _visiveis));
var _larg_max = _gw - 32;

for (var i = 0; i < _visiveis; i++)
{
    var _k = i + scroll;
    if (_k >= array_length(_linhas)) break;
    var _txt = _linhas[_k][0];
    // Corta linhas longas para caber na tela (o relatorio em arquivo tem o texto inteiro).
    if (string_width(_txt) > _larg_max)
    {
        while (string_length(_txt) > 1 && string_width(_txt + "...") > _larg_max)
        {
            _txt = string_copy(_txt, 1, string_length(_txt) - 1);
        }
        _txt += "...";
    }
    draw_set_color(_linhas[_k][1]);
    draw_text(16, _topo + i * _lh, _txt);
}

draw_set_color(_cor_motivo);
draw_text(16, _gh - 40, "Relatorio completo: " + caminho_relatorio);
draw_set_color(c_white);
draw_text(16, _gh - 22, "ENTER volta ao menu   |   roda do mouse rola a lista");
