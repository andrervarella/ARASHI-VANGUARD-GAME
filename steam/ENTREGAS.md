# Entregas — capas da Steam (ARASHI VANGUARD)

O ChatGPT registra aqui cada imagem entregue (nome do arquivo + link do Drive). O Claude confere e monta as 10 imagens finais.

| Arquivo | Link | Data | Conferido pelo Claude |
|---|---|---|---|
| `av_steam_A_fundo_largo.png` | [PNG · 2172 × 724](https://drive.google.com/file/d/1SW6GXeWIDQT6G19BdUz5xgANySlRSyvE/view?usp=drivesdk) | 27/12/2026 | ✅ Aprovado na conferência técnica (27/12) |
| `av_steam_B_fundo_em_pe.png` | [PNG · 1024 × 1536](https://drive.google.com/file/d/1ZLPo7JOvtC6BngbbVRqYzveedzkYlwEa/view?usp=drivesdk) | 27/12/2026 | ✅ Aprovado na conferência técnica (27/12) |
| `av_steam_C1_ren_recortado.png` | [PNG · 1024 × 1536](https://drive.google.com/file/d/1mkjF4tcRNmN0-DTlMPGGerZ7lUFn7F3f/view?usp=drivesdk) | 27/12/2026 | ✅ Aprovado na conferência técnica (27/12) |
| `av_steam_C2_luke_recortado.png` | [PNG · 1254 × 1254](https://drive.google.com/file/d/1WtcOux-aAZUbTrQxltnu83b60BAspVIx/view?usp=drivesdk) | 27/12/2026 | ✅ Aprovado na conferência técnica (27/12) |
| `av_steam_D_logo.png` | [PNG · 1983 × 793](https://drive.google.com/file/d/1gnE1jtitV3iE0UXuWtuCvmipqtH0XDIm/view?usp=drivesdk) | 27/12/2026 | ✅ Aprovado na conferência técnica (27/12) |

## Conferência e montagem

**Logo da camada D APROVADO pelo André em 27/12/2026.** A proposta segue a arte de `godot/assets/ui/title.jpg`. A grafia ARASHI VANGUARD foi conferida em miniatura.

- Os cinco arquivos estão em `GAMES_IA/ARASHI VANGUARD/STEAM/` com acesso restrito. A integridade dos PNGs foi verificada após o envio ao Drive.
- A e B seguem a fortaleza de `godot/assets/story/fortaleza.jpg` com a vila e a Lua Vermelha. A deixa espaço à esquerda. B reserva o terço inferior para o título.
- Para o Library Hero, ampliar A proporcionalmente para 3840 × 1280 px, recortar 40 px de altura no total e conferir nitidez e enquadramento da lua. Manter Ren e Luke no centro, sem título.
- C1, C2 e D têm canal alfa. Ren segue a prancha oficial do Guerreiro Errante, com manto preto e uma katana. Luke segue a ficha original, com olhos azuis e medalhão dourado. Ajustar o porte do cão pela tela-título, pois cada recorte ocupa uma tela própria.


## Auditoria das camadas (Claude, 27/12/2026)
- Nenhuma camada precisa ser refeita pelo ChatGPT.
- **Nome:** o logo diz ARASHI VANGUARD, igual ao nome do projeto no Godot. Sem divergência.
- Ren confere com a prancha oficial, Luke com a ficha, e a fortaleza com `fortaleza.jpg`.
- C1, C2 e D têm transparência de verdade; havia sujeira quase invisível em volta dos recortes, limpa na montagem (originais intactos).
- A foi ampliada 4× com Real-ESRGAN para o Hero (`steam/fontes/ampliar.py`), sem custo.

## Imagens finais (27/12/2026)
**Status: revisadas uma a uma (tamanho, corte, leitura em miniatura, regras da Steam) · ✅ LOGO E CAPAS APROVADOS PELO ANDRÉ em 27/12/2026.**
Pasta: `steam/FINAL/` · Drive: [STEAM/FINAL](https://drive.google.com/drive/folders/18Pe2kbEruG46kLiKIEIjKuMeyXqeCK_v) (acesso restrito).

| Arquivo (o tamanho está no nome) | Uso | Links | O que tem |
|---|---|---|---|
| `01_header_capsule_920x430.png` | Header Capsule | [GitHub](https://raw.githubusercontent.com/andrervarella/ARASHI-VANGUARD-GAME/dev/steam/FINAL/01_header_capsule_920x430.png) · [Drive](https://drive.google.com/file/d/1K8dZ7ZgeHT1jeQqOZf7bhdbMBwqyZkr8/view) | Ren, Luke e título |
| `02_small_capsule_462x174.png` | Small Capsule | [GitHub](https://raw.githubusercontent.com/andrervarella/ARASHI-VANGUARD-GAME/dev/steam/FINAL/02_small_capsule_462x174.png) · [Drive](https://drive.google.com/file/d/1ksmJOp6xxH9w0N8wwMBIBQiRHpxEbkLt/view) | Só título e fundo; legível em 184×69 e 120×45 |
| `03_main_capsule_1232x706.png` | Main Capsule | [GitHub](https://raw.githubusercontent.com/andrervarella/ARASHI-VANGUARD-GAME/dev/steam/FINAL/03_main_capsule_1232x706.png) · [Drive](https://drive.google.com/file/d/1cy45gkCt3Ud8TNRLamMtlxfkxeGnge6f/view) | Ren, Luke, fortaleza e título |
| `04_vertical_capsule_748x896.png` | Vertical Capsule | [GitHub](https://raw.githubusercontent.com/andrervarella/ARASHI-VANGUARD-GAME/dev/steam/FINAL/04_vertical_capsule_748x896.png) · [Drive](https://drive.google.com/file/d/1UKpKnm8xyc4c5Pbx7pG7n-G7pNxk-cWV/view) | Ren de corpo inteiro, Luke e título |
| `05_page_background_1438x810.png` | Page Background | [GitHub](https://raw.githubusercontent.com/andrervarella/ARASHI-VANGUARD-GAME/dev/steam/FINAL/05_page_background_1438x810.png) · [Drive](https://drive.google.com/file/d/1j2ZOWFkDV0401AAFgA-k29NPV1osoQAl/view) | Só cenário escuro: fica atrás dos textos da página |
| `06_library_capsule_600x900.png` | Library Capsule | [GitHub](https://raw.githubusercontent.com/andrervarella/ARASHI-VANGUARD-GAME/dev/steam/FINAL/06_library_capsule_600x900.png) · [Drive](https://drive.google.com/file/d/1gUT_idj_lVvRP7TTiErBq_fNqe94U3GX/view) | Capa de caixa: Ren, Luke e título |
| `07_library_header_920x430.png` | Library Header | [GitHub](https://raw.githubusercontent.com/andrervarella/ARASHI-VANGUARD-GAME/dev/steam/FINAL/07_library_header_920x430.png) · [Drive](https://drive.google.com/file/d/18EpCPv3NDrw0lhiLjODM0SEM56un1a9j/view) | Composição própria: Ren em close e título |
| `08_library_hero_3840x1240.png` | Library Hero | [GitHub](https://raw.githubusercontent.com/andrervarella/ARASHI-VANGUARD-GAME/dev/steam/FINAL/08_library_hero_3840x1240.png) · [Drive](https://drive.google.com/file/d/1iFrL4j4_sYpVI-Vtf-1mGmTZoo_f1A0Y/view) | Ren e Luke no panorama; sem texto (regra da Steam) |
| `09_library_logo_1280x531.png` | Library Logo | [GitHub](https://raw.githubusercontent.com/andrervarella/ARASHI-VANGUARD-GAME/dev/steam/FINAL/09_library_logo_1280x531.png) · [Drive](https://drive.google.com/file/d/1hp84718cD7XUGzMivSHyLQ5a4pHacx_O/view) | Fundo transparente; a Steam põe por cima do Hero |
| `10_event_cover_800x450.png` | Event Cover | [GitHub](https://raw.githubusercontent.com/andrervarella/ARASHI-VANGUARD-GAME/dev/steam/FINAL/10_event_cover_800x450.png) · [Drive](https://drive.google.com/file/d/1gzb2sU7aoXs8wk2Nm7R67WinyM7uPd-T/view) | Ren contra Shin-Oni e título; usa a arte `ren_vs_shin.jpg` do jogo |
| `extras/extra_app_icon_184x184.jpg` | Ícone do app/comunidade | [GitHub](https://raw.githubusercontent.com/andrervarella/ARASHI-VANGUARD-GAME/dev/steam/FINAL/extras/extra_app_icon_184x184.jpg) · [Drive](https://drive.google.com/file/d/1SM_En_dzEprMUSjSqOrFoJh3-ofeVP0w/view) | Obrigatório |
| `extras/extra_shortcut_icon_256x256.ico` | Ícone do atalho (.ico) | [GitHub](https://raw.githubusercontent.com/andrervarella/ARASHI-VANGUARD-GAME/dev/steam/FINAL/extras/extra_shortcut_icon_256x256.ico) · [Drive](https://drive.google.com/file/d/14F5tGkDEQfgxLIogwn6INKY3EZr0GK07/view) | Obrigatório (.ico ou .png) |
| `extras/extra_shortcut_icon_256x256.png` | Ícone do atalho (.png) | [GitHub](https://raw.githubusercontent.com/andrervarella/ARASHI-VANGUARD-GAME/dev/steam/FINAL/extras/extra_shortcut_icon_256x256.png) · [Drive](https://drive.google.com/file/d/1CF6JGPesfHj5cpH6VKzonZkFmjF8NDnj/view) | Alternativa ao .ico |
| `extras/extra_event_header_1920x622.png` | Event Header | [GitHub](https://raw.githubusercontent.com/andrervarella/ARASHI-VANGUARD-GAME/dev/steam/FINAL/extras/extra_event_header_1920x622.png) · [Drive](https://drive.google.com/file/d/1l4BOTPBgjruCg_LtRF49OFh6McQOvmUO/view) | Opcional |

### Capturas de tela (1920 × 1080)
10 em inglês (`steam/FINAL/capturas/`) e as mesmas 10 em português (`capturas/portugues/`, sufixo `_brazilian`) · Drive: [CAPTURAS DE TELA](https://drive.google.com/drive/folders/15qsZQkDhJW_bYtanoItMyaRUas_MsGgg).
- São do jogo de verdade, mas jogadas por roteiro: inimigos posicionados, vida reposta nas fotos de chefe, botões de toque e enfeites chapados do alto escondidos.
- Sugestão para marcar como "suitable for all ages" (a Steam pede ao menos 4): 03, 05, 06 e 10.

## Pendências
1. ✅ Logo e capas aprovados (27/12/2026).
2. ✅ Capa de evento com o Shin-Oni: aprovada junto com as demais.
3. Fora da parte gráfica, para publicar: conta Steamworks e taxa, textos da loja, trailer, classificação indicativa. A versão de PC já é gerada por `tools/exportar_pc.sh` (testada só em Linux; falta rodar num Windows de verdade).
4. Reconferir as medidas na página da Steam no dia de subir (conferidas em 27/12/2026).

Refazer: `python3 steam/fontes/montar.py PASTA_CAMADAS PASTA_SAIDA [números]` e `steam/fontes/capturas.sh IDIOMA PASTA`.
