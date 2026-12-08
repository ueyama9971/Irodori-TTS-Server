# Irodori-TTS-Server 申し送り (Handoff)

- **repo**: `ueyama9971/Irodori-TTS-Server`（upstream `Aratako/Irodori-TTS-Server`）
- **状態**: **v5-Small**（2026-12-08 に v4.1-Small から更新）。OpenAI 互換 API から `ashi` で WAV 取得を黒子が実測
- **詳細**: [docs/setup-windows.md](docs/setup-windows.md)（§7 が v5 への更新と戻し方）
- **起動**: `.\start_server.ps1`（Port 8088）または `start_server.bat`
- **注意**: `pyproject.toml` は隣の `../Irodori-TTS` をローカル参照する。`<Dev>` 配下に両 repo が並んでいることが前提
- **注意（v5）**: `irodori.caption` は 400。`voice_caption`（声）/ `style_caption`（話し方）を使う。絵文字の演出はタグ（`[...]`・`<whisper>`）に置き換わった
