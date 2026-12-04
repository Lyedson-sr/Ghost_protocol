/// Evento Criar - obj_menu

mostrar_controles = false;
mostrar_configuracoes = false;
hover_indice = -1;
hover_voltar = false;
hover_volume_menos = false;
hover_volume_mais = false;

botao_largura = 320;
botao_altura = 56;
botao_espaco = 18;

titulo = "GHOST PROTOCOL";
fonte_menu_titulo = font_add("Segoe UI Semibold", 42, false, false, 32, 255);
if (fonte_menu_titulo == -1) fonte_menu_titulo = -1;

fonte_menu = font_add("Segoe UI", 20, false, false, 32, 255);
if (fonte_menu == -1) fonte_menu = -1;
texto_configuracoes = "AJUSTES";

botoes = [
    "START",
    "CONTROLES",
    texto_configuracoes,
    "SAIR"
];

if (!variable_global_exists("volume_master"))
{
    global.volume_master = 0.65;
}

volume_passo = 0.10;

audio_master_gain(global.volume_master);

if (!audio_is_playing(snd_menu))
{
    audio_play_sound(snd_menu, 0, true);
}

// Acao do botao START. Fica separada do clique para poder ser chamada
// pelos testes automatizados (obj_test_runner).
iniciar_jogo = function()
{
    audio_stop_sound(snd_menu);
    global.game_over_ativo = false;
    global.game_over_msg = "";

    if (global.reset_total_pendente)
    {
        // Reset global de progresso para recomecar do zero.
        global.incidente_001_concluido = false;
        global.incidente_001_confirmado = false;
        global.incidente_002_concluido = false;
        global.incidente_002_confirmado = false;
        global.incidente_003_concluido = false;
        global.incidente_003_confirmado = false;
        global.incidente_004_concluido = false;
        global.incidente_004_confirmado = false;
        global.incidente_005_concluido = false;
        global.incidente_005_confirmado = false;

        // Progresso dos comandos de cada fase no terminal. Sem limpar, o terminal
        // acha que a sequencia ja foi feita e nao conclui a fase na nova partida.
        global.term_estado = {};

        global.incidente_002_pc1_ok = false;
        global.incidente_002_pc2_ok = false;
        global.incidente_002_pc3_ok = false;

        global.incidente_atual = 1;
        global.intro_ligacao_vista = false;
        global.dialogo_aberto = false;
        global.nivel_ameaca_seguranca = 0;

        global.anotacoes_jogador = "";
        global.notas_abertas = false;

        global.jogo_pausado = false;
        global.sala_retorno_pausa = Room1;
        global.forcar_reset_timer = true;

        if (variable_global_exists("sirene_ultimo_min_sound") && global.sirene_ultimo_min_sound != -1)
        {
            audio_stop_sound(global.sirene_ultimo_min_sound);
        }

        if (instance_exists(obj_player))
        {
            with (obj_player)
            {
                aviso_1min_emitido = false;
                aviso_1min_pendente = false;
                sirene_1min_liberada = false;
                sirene_1min_tocando = false;
                sirene_1min_instancia = -1;
                sirene_1min_usando_fallback = false;
                game_over_disparado = false;
                intro_ligacao_estado = 0;
                intro_fala_tocando = false;

                // obj_player e persistente: a Room1 nao recria a instancia,
                // entao a posicao precisa voltar ao spawn manualmente.
                x = xstart;
                y = ystart;
                velh = 0;
                velv = 0;
                movendo = 0;
                lado = 0;
                lado_anterior = lado;
                ultimo_lado_input = lado;
                depth = -y;
            }
        }

        if (instance_exists(obj_dialogo))
        {
            with (obj_dialogo)
            {
                instance_destroy();
            }
        }

        global.reset_total_pendente = false;
        room_goto(Room1);
    }
    else if (variable_global_exists("jogo_pausado") && global.jogo_pausado)
    {
        var _sala_retorno = variable_global_exists("sala_retorno_pausa") ? global.sala_retorno_pausa : Room1;
        global.jogo_pausado = false;
        room_goto(_sala_retorno);
    }
    else
    {
        global.forcar_reset_timer = true;
        room_goto(Room1);
    }
};
