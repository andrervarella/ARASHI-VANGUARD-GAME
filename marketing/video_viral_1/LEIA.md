# Short viral 1 — "Fiz um jogo inteiro pelo celular"

- 30,6 s, 1080x1920, 30 fps. Arquivo final enviado no chat em 25/12/2026 (`ARASHI_short1_celular.mp4`, fora do Git por tamanho).
- Narração: ElevenLabs, voz "Marcio - Viral Hook Narrator" (`plASsyS7JE6GCAvx9uIc`), modelo eleven_multilingual_v2; tempos por palavra em `words.json` (legenda palavra a palavra).
- Música: `music/titulo.mp3` do jogo, abaixada sob a voz (sidechain).
- Gameplay: gravado do próprio jogo com `--comercial --gravar --log` (ver `marketing/comercial_curto/gravar.sh`); trechos escolhidos por `escolher_v1.py` → `trechos.json`.
- Montagem: `montar_v1.py` (gancho em tela preta, jogo dentro de um celular, título fixo no topo, pinturas da história, logo, cartão final "EM BREVE / SEGUE @_avgames").

## Versão 2 (25/12/2026, a que vale)
- Pedido do dono: não citar a profissão ("faço jogos nos intervalos do trabalho"), mostrar características virais do jogo e terminar com "comenta DEMO que eu mando o link".
- Roteiro: gancho do celular → derrota o chefe e rouba o poder → corrente do ferreiro puxando a Seiran do céu → o vira-lata salva o herói → cartão "COMENTA DEMO".
- `montar_v2.py`, `words_v2.json`, `trechos_v2.json` (gravações novas: `seiran_ch` com a corrente e `wu_fu`).
