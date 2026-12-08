<!-- myae:begin -->
| 項目 | 内容 |
|---|---|
| slug | internal-irodori-tts |
| 案件 | Irodori-TTS — 音声合成基盤 |
| 状態 | 🟡 v5 に更新・使う側の追従待ち |
| 手番 | あしさん（v5 の `ashi` の試聴）／使う側（speech-conductor・higgsfield の `caption` 置き換え） |
| 残り | v5-Small に上げた（2026-12-08）。`irodori.caption` は 400 になったので、speech-conductor と higgsfield の Shorts の囁き声は使う側を直すまで止まる。PJ-ARIMA は通るが声が変わる |
| 次の一手 | あしさんが `.scratch/v5-upgrade/v5_ashi*.wav` を聴いて判定 → 使う側の repo で `caption` → `voice_caption` / `style_caption`、絵文字 → タグに置き換え。だめなら setup-windows.md §7 の手順で v4.1 に戻す |
| 更新 | 2026-12-08 |
<!-- myae:end -->

# Progress

現在地のスナップショット。詳細は `docs/history/` を参照。

## 現在地

**2026-12-08 に v4.1-Small → v5-Small へ更新した。** 本体・Server とも upstream を merge（`9dc58fb`・`3673cf8`）、
`.env` のモデルを v5-Small に。OpenAI 互換 API（`127.0.0.1:8088`）から `ashi` で WAV 取得（48 kHz mono・B10 で 3.36 秒）、
`caption` が 400 になることも実測。記録と戻し方は [docs/setup-windows.md](docs/setup-windows.md) §7。

声 `ashi` は登録済みのまま（[docs/voices.md](docs/voices.md)）。v4.1 での「いい感じ」は v5 では未判定。

## 次にやること

1. **あしさんが v5 の `ashi` を聴く**（`.scratch/v5-upgrade/v5_ashi.wav`・`v5_ashi_tag.wav`。比較は v4.1 の B10 `outputs_probe_ashi.wav`・4.44 秒）
2. **使う側を v5 に合わせる**（各 repo のセッションで）
   - speech-conductor: `backends/irodori.py` の `caption` → 参照音声の話者は `style_caption`、`none` は `voice_caption`。`cues.py` の絵文字 → タグ
   - higgsfield: `scripts/shorts_voice.py` の `caption` → `voice_caption`、👂 → `<whisper>…</whisper>`
   - PJ-ARIMA: 送る項目は通る。作り直すなら v4.1 の取りと混ぜない。契約の無音の実測値（頭 0.4〜0.8 秒）が v5 では約 0.25 秒
3. 似かたが足りなければ 30 秒以上になるよう録音を足して `voices.json` の `ref_wavs` に並べる

## 未解決

- 尻の無音は v4.1 より短い（切れてはいない。最後の 50ms は −72 dB）。PJ-ARIMA の `silenceremove` の前提が変わるかは PJ-ARIMA 側で確かめる
- `test_api_output*.wav`・`outputs_probe_ashi*.wav`・`server_*.log`（2026-09-15 の起動ログ）が repo 直下に転がっている（gitignore 対象・未追跡）
