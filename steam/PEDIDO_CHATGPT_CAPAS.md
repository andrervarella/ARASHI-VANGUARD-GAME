# Pedido para o ChatGPT — camadas das capas da Steam (ARASHI VANGUARD)

Repositório `andrervarella/ARASHI-VANGUARD-GAME`, branch `dev`. Especificação completa: `steam/CAPAS_STEAM.md`.

**Status: ENTREGUE e conferido em 27/12/2026.** Nada a refazer.

## Prompt curto que o André cola no ChatGPT
```
Leia steam/PEDIDO_CHATGPT_CAPAS.md no repositório andrervarella/ARASHI-VANGUARD-GAME (branch dev) e gere as 5 imagens pedidas lá, uma por vez, na maior resolução possível, usando as referências indicadas. Salve no Google Drive em GAMES_IA/ARASHI VANGUARD/STEAM/ com os nomes indicados e registre os links em steam/ENTREGAS.md.
```

## O que gerar (5 imagens, uma de cada vez)
Estilo geral: pintura cinematográfica dark (mesmo estilo das artes de história do jogo, ex.: godot/assets/story/), Japão feudal sombrio com Lua Vermelha, Ren Arashi realista, nada infantil.

1. **`av_steam_A_fundo_largo.png`** — Panorama bem largo da fortaleza de Shin-Oni e da vila sob a Lua Vermelha, pintura cinematográfica dark, sem personagens e sem texto; lado esquerdo mais calmo.
2. **`av_steam_B_fundo_em_pe.png`** — Mesma cena em pé (vertical), Lua Vermelha no alto, sem personagens e sem texto; terço de baixo mais calmo.
3. **`av_steam_C1_ren_recortado.png`** — Ren Arashi de corpo inteiro, manto preto, katana em punho, fiel à prancha oficial; fundo transparente.
4. **`av_steam_C2_luke_recortado.png`** — Luke de corpo inteiro (olhos azuis, medalhão dourado), atento; fundo transparente.
5. **`av_steam_D_logo.png`** — Logo ARASHI VANGUARD (escrita exatamente assim) em PNG transparente, no espírito da tela-título (godot/assets/ui/title.jpg): forte, legível pequeno, sem slogan.

## Regras
- Usar as referências do repositório como base (rosto, roupa, cores, proporção): `assets/referencias-aprovadas/protagonistas/Ren_Guerreiro_Errante_prancha_OFICIAL.png`, `assets/referencias-aprovadas/luke/Luke_ficha_conceitual_original.png`, `assets/referencias-aprovadas/protagonistas/Ren_Luke_poster_original.png`, `assets/referencias-aprovadas/chefes/AV-POSTER-002_chefes_chefe_final_v3.png`, `godot/assets/ui/title.jpg`.
- Sem nenhum texto nas imagens, exceto a de logo. Sem marca d'água, sem moldura.
- Personagens recortados com fundo **transparente de verdade** (PNG com canal alfa), inteiros, com margem em volta.
- Fundos com espaço livre: um lado mais calmo onde o logo e o personagem vão ser colocados depois.
- Nada que contradiga o jogo (roupa, arma, escala, cenário de outro lugar).
- Depois de gerar, registrar em `steam/ENTREGAS.md` o nome e o link de cada arquivo. O Claude monta as 10 imagens finais a partir delas.
