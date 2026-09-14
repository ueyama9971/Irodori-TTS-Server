<!-- myae:begin -->
| 項目 | 内容 |
|---|---|
| slug | internal-irodori-tts |
| 案件 | Irodori-TTS — 音声合成基盤 |
| 状態 | 🟢 動いている |
| 手番 | 自分 |
| 残り | 導入・fork・盤面登録は完了。用途が未決——ComfyUI 計画の「段階 4（IRODORI TTS）」に繋ぐか、単体の音声 API か |
| 次の一手 | 用途のブレスト 1 本（ComfyUI 段階 4 か単体 API か）。先に ComfyUI 側の `Progress.md` で段階 4 の前提を読む |
| 更新 | 2026-09-14 |
<!-- myae:end -->

# Progress

現在地のスナップショット。詳細は `docs/history/` を参照。

## 現在地

Windows / RTX 5070 Ti でローカル動作。OpenAI 互換 API（`127.0.0.1:8088`）から WAV が取れる（2026-09-14 黒子実測）。
導入記録は [docs/setup-windows.md](docs/setup-windows.md)、即時参照は [HANDOFF.md](HANDOFF.md)。

## 次にやること

1. **用途のブレスト**（`superpowers:brainstorming`）。ComfyUI 計画の「段階 4（IRODORI TTS）」は前提未確認のまま置かれている。
   本 repo がその答えになるのか、単体の音声 API として別に育てるのかを先に決めないと、次に何を作るかが定まらない。
   入口は ComfyUI 側の `Progress.md`（段階 4 の記述）を読むところから
2. 参照音声（`voices/`）を使ったクローン生成の実測。caption 生成しか試していない
3. 盤面へタスクを 1 件（用途決め）。今セッションは MCP の slug 一覧が古くて足せなかった

## 未解決

- `test_api_output.wav`（Anti2.0 生成）と `test_api_output_kuroko.wav` が repo 直下に転がっている（gitignore 対象）。`outputs/` へ寄せるかは未決
