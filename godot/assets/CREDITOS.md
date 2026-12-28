# Créditos e origem dos assets de runtime (fases 1 e 2)

| Pasta | Origem | Licença/observação |
|---|---|---|
| `sprites/ren` | PixelLab, personagem `036acc6d` (Ren V2, DEC-017) a partir da ficha oficial | conta do dono |
| `sprites/baku`, `sprites/xui`, `sprites/luke` | PixelLab `777192ba`, `68e751b0`, `ca9f89d4` (a partir das fichas oficiais) | conta do dono |
| `sprites/guarda`, `oni`, `servo`, `espirito` | PixelLab `ed0bd480`, `e93af51d`, `752da47b`, `5d676ab0` (personagens secundários inventados) | conta do dono |
| `sprites/tetsu` | PixelLab `d2ca4bb1` (mestre Tetsu, inventado a partir de docs/13) | conta do dono |
| `bg/*.png` | PixelLab `create_image_pro` com recortes da prancha de ambientes oficial (`assets/referencias-pipeline/cenarios`) | conta do dono |
| `story/*.jpg`, `portraits/*.jpg` (exceto tetsu), `ui/title.jpg` | recortes das artes oficiais ilustradas de 16/11 (sem fotos reais) | artes do dono |
| `portraits/tetsu.jpg` | ampliação do sprite do Tetsu | conta do dono |
| `sfx/*.ogg` | **Oculus Audio Pack 1 — Meta, CC BY 4.0** (`sfx/LICENSE_Oculus_Audio_Pack.txt`) | crédito obrigatório (na tela de créditos) |
| `fonts/*.ttf` | DejaVu Serif/Sans Bold (`fonts/LICENSE_DejaVu.txt`) | livre |
| músicas | PixelLab `create_music` (biblioteca do dono); no link Web são baixadas no deploy para `/music/` | conta do dono |

Quadros extraídos com `tools/montar_anim.py` (prévias do workbench do PixelLab, fundo removido por cor).

## Acréscimos v0.3 (16/11/2026)
| Pasta | Origem |
|---|---|
| `story/*.png` (mapa, aldeia, ritual, lua_vermelha, portao_trancado, fuga, refugio) e `bg/refugio.png` | PixelLab `create_image_pro` 688×384 (estilo dos cenários do jogo) |
| `icons/*.png` (coletáveis, itens, poderes) e `props/*.png` (caixa, pedra, plataformas, mesa, telhado, parede rachada, torii, portão, chãos) | PixelLab `create_image_pixen` |
| `fx/*.png` (onda de brasa, brasa do oni, acerto, aparo, vapor, onda de choque, defesa) | PixelLab VFX workbench (salvos em "My effects" do dono) |
| `sprites/ren/guard_*` | PixelLab, animação do Ren `036acc6d` |

## Acréscimos v0.4 (16/11/2026)
- `ui/btn_*.png`, `ui/placa.png`: PixelLab `create_image_pixen`. `bg/refugio.png` refeito sem pessoas (PixelLab `create_image_pro`). `sprites/ren/{thrust,rising,finisher}_*`: animações do Ren `036acc6d`.

## Acréscimos v0.5 (16/11/2026)
| Arquivo | Origem |
|---|---|
| `props/portao_aberto.png`, `props/toldo.png`, `props/aldeao_1.png`, `props/aldeao_2.png` | PixelLab `create_image_pixen` |
| `sprites/luke_rua/*` (Luke de rua, sem lenço, com pingente) | PixelLab, estado do personagem Luke |
| `sprites/ren/run_*` (10 quadros), `roll_*`, `fall_*` | PixelLab, animações do personagem Ren |
| `sprites/ren_carmesim/*` (Forma Carmesim) | PixelLab, estado "Forma Carmesim" do personagem Ren (`36f2ce1b`), a partir da ficha AV-FIC-002 |
| `icons/carmesim.png` | PixelLab `create_image_pixen` |

## Acréscimos v0.7 (16/11/2026)
| Arquivo | Origem |
|---|---|
| `props/altar.png`, `props/nevoa.png`, `props/selo_carmesim.png` | PixelLab `create_image_pixen` |
| `sprites/ren/tired_*` (Ren ofegante) | PixelLab, animação do Ren `036acc6d` |
| `sfx/sino.ogg`, `sfx/esquiva.ogg` | Sintetizados por código (Python/numpy), originais do projeto |

## Acréscimos v0.8 (16/11/2026)
| Arquivo | Origem |
|---|---|
| `props/caixa.png`, `props/pedra.png`, `props/altar.png` (lanterna de pedra) | PixelLab `create_image_pixen` (substituem as versões isométricas) |

## Acréscimos v0.9 (16/11/2026)
| Arquivo | Origem |
|---|---|
| `props/chao_*.png` | Recortes do piso dos próprios fundos (PixelLab) de cada fase, espelhados |
| `props/jaula.png`, `props/aldeao_3..8.png`, `props/refugiado_1..4.png` | PixelLab `create_image_pixen` |
| `sprites/ren/walk_*`, `sprites/ren_carmesim/walk_*` | PixelLab, animações dos personagens Ren `036acc6d` e `36f2ce1b` |
| `portraits/luke_rua.jpg` | Recorte da expressão "Neutro" da ficha oficial do Luke (sem lenço) |

## Acréscimos v0.10 (17/11/2026)
| Arquivo | Origem |
|---|---|
| `story/riqueza.png`, `story/dominio.png` | PixelLab `create_image_pro` (estilo da imagem `ritual`) |
| `props/casa.png`, `barraca.png`, `carroca.png`, `forja.png`, `barris.png`, `cerca.png` | PixelLab `create_image_pixen` |
| Música "abertura" e efeitos "ganido"/"choro" | Biblioteca PixelLab do dono, baixados no build (não ficam no repositório) |
| `story/humildes.png`, `story/ren_luke_estrada.png` | PixelLab `create_image_pro` (estilo da imagem `ritual`; referências: sprites do Ren e do Luke) |

- v0.13: `props/servo_acorrentado.png`, `props/santuario_quebrado.png`, `props/espadas_quebradas.png` — PixelLab Pixen (4 gerações, 1 refeita). `portraits/shin.jpg` e `story/shin_sombra.png` — recortes do pôster aprovado AV-POSTER-002 (arte do dono via Fenaky).

- v0.14: `sprites/ald_*` (10 aldeões) — PixelLab v3 a partir das fichas do dono (ChatGPT); chutes do Ren e da Forma Carmesim — PixelLab esqueleto; `props/barricada.png` — PixelLab Pixen; `sfx/coracao.ogg` — sintetizado; `story/shin_sombra.jpg`, `story/portao_eixo.jpg`, `story/ren_vs_shin.jpg`, `portraits/shin.jpg` — artes do dono (ChatGPT).

- v0.15: músicas `fase_ferreiros`, `fase_torii`, `fase_palacio`, `memoria` — PixelLab create_music (biblioteca do dono, links secretos no build); `sfx/rasgo.ogg` — sintetizado.

- v0.16: `bg/masmorra.png` — PixelLab Pro (estilo do fundo dos Ferreiros); `props/cela_porta.png` — PixelLab Pixen; músicas `chefe_baku`, `chefe_xui` — PixelLab create_music.

- v0.17: `bg/mosteiro.png`, `bg/porto.png` — PixelLab Pro (estilo dos fundos anteriores); `props/chao_mosteiro.png`, `props/chao_porto.png` — recortes desses fundos; `sprites/monge`, `sprites/ladrao` — PixelLab v3 (texto) + animação v3; `sprites/wu`, `sprites/kairen` — fichas oficiais AV-FIC-007/004 do dono redesenhadas em PixelLab Pro com o sprite do Ren como estilo, depois personagem v3; `story/wu.jpg`, `story/kairen.jpg`, `portraits/wu.jpg`, `portraits/kairen.jpg` — recortes das artes individuais aprovadas (logo removido); ícones `vazio`, `coleta`, `contas`, `incensario`, `sandalia_nevoa`, `luva`, `talisma`, `anel` e objetos `sino_grande`, `lanterna_pedra`, `estatua_monge`, `bau`, `bau_aberto`, `caixas_porto`, `ancora` — PixelLab Pixen; músicas `fase_mosteiro`, `fase_porto`, `chefe_wu`, `chefe_kairen` — PixelLab create_music (links secretos no build).

- v0.18: `bg/refugio_chamas.png`, `bg/laminas.png` — PixelLab Pro; `sprites/executor`, `mei`, `servo`, `espirito`, `monge`, `ladrao` — fichas do dono (ChatGPT/Drive) redesenhadas em PixelLab Pro com o sprite do Ren como estilo + v3; `portraits/executor.jpg`, `portraits/mei.jpg`, `story/mei.jpg` — recortes das fichas do dono; `assets/fx/*.png` (exceto `mao.png`, Pixen) — gerados por `tools/gerar_fx.py`; `props/tumulo.png`, `espelho.png`, `jaula_vazia.png` e ícones `reflexo`, `espelho_obsidiana`, `manto_reflexo`, `anel_imitacao` — PixelLab Pixen; músicas `fase_cerco`, `chefe_executor`, `fase_laminas`, `chefe_mei` — PixelLab create_music.

- 27/12/2026: `portraits/yuna|jun|hana|leila|goro.jpg` — recortes de `story/aliados_selos.jpg` (P21); `portraits/tetsu.jpg` e `story/ren_caido.jpg` — P05 e P04; `portraits/antigo.jpg` — ficha do dono (`ferreiro_antigo_ficha.jpg`); `portraits/ren_cicatriz.jpg` — prancha oficial do Ren.

- 27/12/2026: `story/` P23–P34, P47 e P48 e `portraits/guarda.jpg` (P49) — ChatGPT/Codex, enviados pelo dono; flor do portão igualada por edição em aldeia, lua_vermelha e fuga; `props/portao*.png` recoloridos por `tools/portao_flor.py`.
