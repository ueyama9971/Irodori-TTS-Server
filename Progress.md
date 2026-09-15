<!-- myae:begin -->
| 項目 | 内容 |
|---|---|
| slug | internal-irodori-tts |
| 案件 | Irodori-TTS — 音声合成基盤 |
| 状態 | 🟢 動いている |
| 手番 | 自分 |
| 残り | 用途が決まった: PJ-ARIMA の日本語ナレーション（あしさんの声・`ashi` 登録済）。工程は PJ-ARIMA 側に作る。本 repo は声を返すだけ |
| 次の一手 | PJ-ARIMA 側で実装計画 → /plan-review → 実装。本 repo は `start_server.ps1` を別ターミナルで上げておくだけ。当たりが悪ければ 60 秒前後を録って登録し直す |
| 更新 | 2026-09-15 |
<!-- myae:end -->

# Progress

現在地のスナップショット。詳細は `docs/history/` を参照。

## 現在地

Windows / RTX 5070 Ti でローカル動作。OpenAI 互換 API（`127.0.0.1:8088`）から WAV が取れる（2026-09-14 黒子実測）。
導入記録は [docs/setup-windows.md](docs/setup-windows.md)、即時参照は [HANDOFF.md](HANDOFF.md)。

**用途は決まった（2026-09-15）**: PJ-ARIMA（有田焼 180 秒映像）の日本語テロップを、あしさんの声で読み上げて音あり版を作る。
声 `ashi` は登録済み（[docs/voices.md](docs/voices.md)・B10 で 4.44 秒／窓 5 秒・あしさん判定「いい感じ」）。
設計書は PJ-ARIMA 側 `docs/specs/2026-09-15-narration-tts-design.md`。**本 repo はコードを触らない。**
ComfyUI 計画の「段階 4」は「ComfyUI ノードではなく外部サーバー」で前提解消。

## 次にやること

1. **PJ-ARIMA 側で進める**（実装計画 → `/plan-review` → 実装）。本 repo でやることは `start_server.ps1` を**別ターミナルで**上げておくだけ。
   エージェントの背景タスクで上げるとセッション終了で死ぬ
2. 声の当たりが悪ければ、60 秒前後の録音を `voices/ashi/` に足して `voices.json` の `ref_wavs` に追加（合計 120 秒まで）。サーバー再起動で反映
3. ComfyUI 側の `Progress.md`「段階 4 の前提が未確認」を「外部サーバー・PJ-ARIMA で使用中」に書き換える（ComfyUI のセッションで）

## 未解決

- `test_api_output*.wav`・`outputs_probe_ashi*.wav` が repo 直下に転がっている（gitignore 対象）。`outputs/` へ寄せるかは未決
- 参照音声を足したときの当たりの変化は未実測（24 秒で足りている）
