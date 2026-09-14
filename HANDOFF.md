# Irodori-TTS-Server 申し送り (Handoff)

- **repo**: `ueyama9971/Irodori-TTS-Server`（upstream `Aratako/Irodori-TTS-Server`）
- **状態**: セットアップ済。OpenAI 互換 API 疎通は Anti2.0 の実測（2026-09-14）、黒子は未確認
- **詳細**: [docs/setup-windows.md](docs/setup-windows.md)
- **起動**: `.\start_server.ps1`（Port 8088）または `start_server.bat`
- **注意**: `pyproject.toml` は隣の `../Irodori-TTS` をローカル参照する。`<Dev>` 配下に両 repo が並んでいることが前提
