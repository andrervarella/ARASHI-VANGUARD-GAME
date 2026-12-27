# Capas da Steam — ARASHI VANGUARD

**Pedido do dono (26/12/2026, vale para todos os jogos da AV Games):** deixar pronto tudo o que a Steam pede de imagem, para na hora de publicar só subir. Status: **MONTADAS em 27/12/2026**, em `steam/FINAL/`, **APROVADAS pelo dono em 27/12/2026** (ver `steam/ENTREGAS.md`).

## Método: arte em CAMADAS (para não refazer tudo a cada tamanho)
O ChatGPT não gera nos tamanhos exatos da Steam. Então:
1. **ChatGPT gera as CAMADAS** (pedido em `steam/PEDIDO_CHATGPT_CAPAS.md`):
   - **Camada A — Fundo largo**, sem personagens e sem texto, o mais largo possível (panorâmico).
   - **Camada B — Fundo em pé**, mesma cena, sem personagens e sem texto (para as imagens 4 e 6).
   - **Camada C — Personagens recortados** em PNG com fundo transparente, grandes e inteiros (cabeça aos pés).
   - **Camada D — Logo** em PNG transparente, alta resolução.
2. **Claude monta as 10 imagens** nos tamanhos exatos a partir das camadas, confere legibilidade, cortes e coerência, e entrega prontas para subir.

## As 10 imagens
| # | Imagem (nome na Steam) | Tamanho exato | Formato | O que vai nela |
|---|---|---|---|---|
| 1 | Header Capsule (cápsula do topo) | 920 × 430 | PNG | Ren Arashi (manto preto, katana) com o Luke ao lado, Lua Vermelha atrás; LOGO à direita ou embaixo. |
| 2 | Small Capsule (cápsula pequena) | 462 × 174 | PNG | Só o LOGO quase enchendo a imagem, com um pedaço da arte atrás. Tem que ser legível bem pequeno (aparece em listas). |
| 3 | Main Capsule (vitrine da página inicial) | 1232 × 706 | PNG | Ren em primeiro plano, Luke ao lado, silhuetas dos chefes/fortaleza de Shin-Oni sob a Lua Vermelha ao fundo; LOGO grande. |
| 4 | Vertical Capsule (cápsula em pé) | 748 × 896 | PNG | Em pé: Ren de corpo inteiro com a katana, Luke aos pés, fortaleza e Lua Vermelha atrás; LOGO no terço de baixo. |
| 5 | Page Background (fundo da página) | 1438 × 810 | PNG | Só o cenário (vila/fortaleza sob a Lua Vermelha), escuro e discreto, sem personagem principal, sem texto. |
| 6 | Library Capsule (capa da biblioteca, "capa de caixa") | 600 × 900 | PNG | Capa de caixa em pé: Ren encarando com a katana, Luke ao lado, Lua Vermelha; LOGO bem legível. |
| 7 | Library Header (cabeçalho da biblioteca) | 920 × 430 | PNG | Mesma composição da imagem 1 (pode ser a mesma imagem). |
| 8 | Library Hero (fundão da biblioteca) | 3840 × 1240 | PNG | Panorama largo da fortaleza de Shin-Oni sob a Lua Vermelha, Ren e Luke pequenos no miolo central, sem texto e sem logo. |
| 9 | Library Logo (logo da biblioteca) | 1280 de largura e/ou 720 de altura | PNG transparente | Só o LOGO, fundo 100% transparente. A Steam coloca ele por cima da imagem 8. |
| 10 | Event Cover (capa de evento/atualização) | 800 × 450 | PNG | Ren em golpe de katana + LOGO; para anunciar demo e atualizações. |

## Regras da Steam que valem para todas
- Tamanhos de agosto/2024 (os antigos não são mais aceitos). Conferir a página oficial antes de subir: https://partner.steamgames.com/doc/store/assets
- Nas cápsulas, o ÚNICO texto permitido é o nome do jogo (logo). Nada de slogan, nota, prêmio, "compre já", preço, frase de efeito.
- Imagens 1 e 2: não deixar o logo no canto superior esquerdo (a Steam põe faixa de "DEMO"/desconto ali).
- Imagem 8 (Hero): **sem texto e sem logo**. O miolo 860 × 380 no centro nunca é cortado: rosto/ação principal ali. Deixar o canto inferior esquerdo mais calmo (o logo entra ali por cima).
- Mesma identidade em todas: mesmo personagem, mesma roupa, mesmas cores, mesmo logo. Nada que contradiga o jogo (escala, roupa, arma, cenário).

## Extras (não são do ChatGPT)
- **Capturas de tela** 1920 × 1080, no mínimo 5: o Claude grava do jogo de verdade (a Steam exige gameplay real).
- **Ícone** da comunidade 184 × 184 e ícone do app: o Claude recorta do logo/personagem.

## Referências do jogo (usar sempre, não inventar)
- `assets/referencias-aprovadas/protagonistas/Ren_Guerreiro_Errante_prancha_OFICIAL.png` — Ren oficial (manto preto, katana; cabelo um pouco mais comprido que nas fotos)
- `assets/referencias-aprovadas/luke/Luke_ficha_conceitual_original.png` — Luke oficial (olhos azuis, medalhão dourado)
- `assets/referencias-aprovadas/protagonistas/Ren_Luke_poster_original.png` — pôster Ren + Luke
- `assets/referencias-aprovadas/chefes/AV-POSTER-002_chefes_chefe_final_v3.png` — pôster dos chefes (aprovado, v3)
- `godot/assets/ui/title.jpg` — arte da tela-título (referência do nome ARASHI VANGUARD)

## Atenção
O logo isolado é a camada D (final em `steam/FINAL/09_library_logo_1280x531.png`). Aprovado pelo dono em 27/12/2026.
