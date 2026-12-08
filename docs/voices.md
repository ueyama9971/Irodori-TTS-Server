# 声の登録（voice cloning の参照音声）

`voices/` は gitignore 済み（`voices/*`・`*.wav`）。**録音も `voices.json` も fork（public）には出ない。**
この文書だけが git に残る。

## 置き場と書式

```text
voices/
├── ashi/
│   └── ashi_260915.wav      # あしさんの録音（24.2 秒・96 kHz stereo・2026-09-15）
└── voices.json
```

```json
{
  "ashi": {
    "ref_wavs": ["ashi/ashi_260915.wav"]
  }
}
```

- パスは `voices/` からの相対。複数クリップは `ref_wavs` の配列で 1 つの voice ID に束ねる（合計 120 秒まで・v4 Small / v5 Small とも）
- サンプルレート・チャンネル数はそのままでよい。本体（`irodori_tts/codec.py`）が 48 kHz に resample する **[実測:黒子 2026-09-15]**
- 登録の確認: `curl http://127.0.0.1:8088/v1/audio/voices` に `id` が出る（サーバー起動時に読む。足したら再起動）

## 録音の目安

- 30〜60 秒。静かな部屋。普段の語り口で**文章**を読む（単語の羅列より文のほうが声の癖が乗る）
- mono・44.1k か 48k が素直だが、上記の通り変換は要らない
- 24 秒の録音でも当たりは取れた（あしさん判定「いい感じ」・2026-09-15）。似ていなければ長くする

## 使い方

```json
{"model":"irodori-tts","input":"鉄が少ないほど、焼いたとき、白くなる。","voice":"ashi","response_format":"wav","irodori":{"seed":1234}}
```

Windows の curl は日本語 JSON を `-d` 直書きすると 400 になる。ファイルに書いて `--data-binary @req.json` で送る。

## 実測（2026-09-15・RTX 5070 Ti・v4.1-Small bf16）

| 文 | 尺 | 生成 |
|---|---|---|
| B10「鉄が少ないほど、焼いたとき、白くなる。」（PJ-ARIMA テロップ） | 4.44 秒 | 4.1 秒 |
| 長文サンプル（約 90 字・自動チャンクあり） | 15.2 秒 | 2.3 秒 |

## v5-Small での変化（2026-12-08）

- 同じ文・同じ seed 1234 でも別の声になる。B10 は 4.44 秒 → **3.36 秒**、往復 7.9 秒（初回）**[実測:黒子]**。
  v4.1 で作った取りと v5 の取りを 1 本の中で混ぜないこと
- v5 のモデルカードは参照音声を **30 秒以上**勧めている（短い 1 本だと似かたが落ちる）。`ashi` は 24 秒 1 本。
  似ていなければ、録音を足して `ref_wavs` に並べる（複数の短いクリップを並べるのが学習時の形）
- タグを書かないと平板に読みやすい。話し方を付けるなら文頭に `[calm, warm]` のような英語の自由タグ、
  または `irodori.style_caption`。`irodori.caption` は 400 で弾かれる
- 試し出力: `.scratch/v5-upgrade/v5_ashi.wav`（素）・`v5_ashi_tag.wav`（`[calm, warm]` 付き）
- **あしさん判定「これでいい」（2026-12-08）**。24 秒 1 本のまま v5 で使う。録音の足し増しは今は要らない

## 使っている案件

- **PJ-ARIMA**（有田焼 180 秒映像の日本語ナレーション）。契約は PJ-ARIMA 側 `docs/contracts/irodori-tts-api.md`、
  設計は `docs/specs/2026-09-15-narration-tts-design.md`。本 repo はコードを触らず、声を返すだけ
