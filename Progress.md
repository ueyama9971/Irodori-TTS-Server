<!-- myae:begin -->
| 項目 | 内容 |
|---|---|
| slug | internal-irodori-tts |
| 案件 | Irodori-TTS — 音声合成基盤 |
| 状態 | 🟢 動いている |
| 手番 | 自分 |
| 残り | fork 2 本（`ueyama9971/Irodori-TTS-Server` / `Irodori-TTS`）と MyAE_Dashboard の slug 追加が **未 push**（auto mode で止まった）。ComfyUI 計画の「段階 4（IRODORI TTS）」との接続は未整理 |
| 次の一手 | あしさんが 3 repo を push → 用途（ComfyUI 段階 4 か単体 API か）を決めるブレスト |
| 更新 | 2026-09-14 |
<!-- myae:end -->

# Progress

現在地のスナップショット。詳細は `docs/history/` を参照。

## 現在地

Windows / RTX 5070 Ti でローカル動作。OpenAI 互換 API（`127.0.0.1:8088`）から WAV が取れる（2026-09-14 黒子実測）。
導入記録は [docs/setup-windows.md](docs/setup-windows.md)、即時参照は [HANDOFF.md](HANDOFF.md)。

## 次にやること

- 3 repo の push（本 repo・`Irodori-TTS`・`MyAE_Dashboard`）
- 用途のブレスト（ComfyUI 計画の段階 4 として使うのか、単体の音声 API として使うのか）
- 参照音声（`voices/`）を使ったクローン生成の実測
