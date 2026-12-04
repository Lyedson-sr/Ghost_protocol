/// Evento Etapa - obj_test_runner

if (estado == "fim")
{
    if (mouse_wheel_down()) scroll += 3;
    if (mouse_wheel_up()) scroll = max(0, scroll - 3);
    if (keyboard_check_pressed(vk_enter))
    {
        room_goto(Room_Menu);
        instance_destroy();
    }
    exit;
}

if (indice_teste >= array_length(testes))
{
    finalizar();
    exit;
}

var _t = testes[indice_teste];

// Todo teste comeca do mesmo estado (fases zeradas, sem terminal/caderno abertos).
if (!teste_iniciado)
{
    resetar_estado();
    random_set_seed(1234);
    teste_iniciado = true;
    indice_passo = 0;
    espera = 0;
}

// Passos instantaneos rodam no mesmo frame; para no primeiro que precisa esperar.
repeat (100)
{
    if (indice_passo >= array_length(_t.passos))
    {
        registrar_resultado(true, "");
        break;
    }

    var _p = _t.passos[indice_passo];
    var _res = -1;
    falha = "";
    try
    {
        _res = executar_passo(_p);
    }
    catch (_e)
    {
        _res = -1;
        falha = "erro de execucao: " + ((is_struct(_e) && variable_struct_exists(_e, "message")) ? _e.message : string(_e));
    }

    var _rotulo = "passo " + string(indice_passo + 1) + " (" + string(_p[0]) + "): ";

    if (_res == -1)
    {
        registrar_resultado(false, _rotulo + falha);
        break;
    }

    if (_res == 1)
    {
        indice_passo++;
        espera = 0;
        continue;
    }

    // _res == 0: o passo esta esperando algo (saida do terminal, troca de sala...).
    espera++;
    var _limite = (_p[0] == "fuzz") ? _p[1] * 10 : limite_espera;
    if (espera > _limite)
    {
        registrar_resultado(false, _rotulo + "tempo esgotado");
    }
    break;
}
