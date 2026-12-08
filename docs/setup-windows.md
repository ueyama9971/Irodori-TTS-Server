# Irodori-TTS Windows 導入記録・申し送り

**起草**: 2026-09-14 Antigravity 2.0（Anti2.0）／ 2026-09-14 黒子（Claude Code）が規約に合わせて改稿
**対象ホスト**: Intel-AE-X（`INTEL-AE-X`）
**対象 repo**: `ueyama9971/Irodori-TTS`（upstream `Aratako/Irodori-TTS`）／ `ueyama9971/Irodori-TTS-Server`（upstream `Aratako/Irodori-TTS-Server`）

> **パス表記**: 作業フォルダは `<Dev>` と書く。解決は
> `$Dev = if ($env:COMPUTERNAME -eq 'DESKTOP-3PCOCUE') { 'C:\Dev' } else { 'C:\Users\ueyam\Dev' }`
> （正本は `~/.claude/CLAUDE.md` のマシン表）。

> **確信度の札**: 各項目に **[実測:Anti2.0]**（Anti2.0 が 2026-09-14 に測った）／ **[実測:黒子]**／
> **[未確認]**（黒子はまだ再現していない）を付ける。札の無い行は設計・構成の記述で、測定値ではない。

---

## 1. ホスト環境 [実測:Anti2.0]

| 項目 | 値 | 含意 |
|---|---|---|
| OS | Windows 11 Pro (10.0.26200) | `PYTHONUTF8=1` 前提 |
| GPU / VRAM | NVIDIA GeForce RTX 5070 Ti / 16GB（`nvidia-smi`, CUDA 13.3） | Blackwell `sm_120` |
| RAM / ディスク | 64GB / C: 空き 540GB+ | 余力あり |
| Python | uv 管理 `cpython-3.12.13` | 両 repo の `.venv` は 3.12 固定 |
| PyTorch | `2.10.0+cu128` | `sm_120` をネイティブ認識 |
| ツール | Git 2.55.0 / uv 0.11.29 / FFmpeg 8.1.2 | PATH 疎通済 |

## 2. 配置

```text
<Dev>\
├── Irodori-TTS\                 # 本体（推論・CLI・Gradio WebUI）
│   ├── .venv\                   # Python 3.12 / torch 2.10.0+cu128
│   ├── .python-version          # 3.12（upstream は 3.10）
│   ├── pyproject.toml           # sentencepiece>=0.2.0 に変更
│   ├── outputs\                 # テスト音声（.wav）
│   ├── voices\                  # 参照音声（クローン元 WAV）
│   ├── start_webui.ps1 / .bat   # WebUI 起動（Port 7861）
│   └── HANDOFF.md
└── Irodori-TTS-Server\          # OpenAI 互換 API（FastAPI / Uvicorn）
    ├── .venv\                   # 同上
    ├── .python-version          # 3.12（v5 で upstream も 3.12）
    ├── pyproject.toml           # ../Irodori-TTS をローカル参照 & sentencepiece>=0.2.0
    ├── .env                     # gitignore 済。127.0.0.1:8088 / v5-Small / bf16。秘匿値は無い
    ├── voices\
    ├── start_server.ps1 / .bat  # API 起動（Port 8088）
    ├── docs\setup-windows.md    # この文書
    └── HANDOFF.md
```

## 3. upstream から変えた点と理由

### 3.1 sentencepiece の Windows wheel 問題 [実測:Anti2.0]

- **事象**: upstream の `pyproject.toml` は `sentencepiece>=0.1.99,<0.2`。Windows / Python 3.12 向け
  バイナリ wheel が無く、C++ ソースビルドが走って失敗する
- **処置**: 両 repo で `sentencepiece>=0.2.0`（0.2.2 wheel あり）に緩めて `uv lock` 再生成
- **注意**: upstream を取り込むときに `<0.2` へ戻さないこと

### 3.2 Server → 本体のローカル参照

- **事象**: Server の既定依存は GitHub 上の `Aratako/Irodori-TTS` を指すので、3.1 の未修正制約を引き込む
- **処置**: `Irodori-TTS-Server/pyproject.toml` の `[tool.uv.sources]` に
  `irodori-tts = { path = "../Irodori-TTS" }` を追加
- **含意**: `<Dev>` 配下に両 repo が並んでいることが前提。片方だけ clone しても動かない

### 3.3 Python 3.10 → 3.12

- 両 repo の `.python-version` を `3.12` に。理由は 3.1（3.12 なら 0.2.x の wheel がある）と
  ホストの uv 管理 Python が 3.12 だったこと

## 4. 起動

### WebUI（Gradio / VoiceDesign）

```powershell
& "$Dev\Irodori-TTS\start_webui.ps1"     # または start_webui.bat をダブルクリック
```

- `http://localhost:7861`
- 中身は `uv run --no-sync python gradio_app.py --server-name 127.0.0.1 --server-port 7861`
  （v5 で `gradio_app_voicedesign.py` は消え、Voice Design は `gradio_app.py` に統合された）

### OpenAI 互換 API サーバー

```powershell
& "$Dev\Irodori-TTS-Server\start_server.ps1"   # または start_server.bat
```

- ヘルスチェック `GET http://127.0.0.1:8088/health`
- 生成 `POST http://127.0.0.1:8088/v1/audio/speech`
- 中身は `uv run --no-sync python -m irodori_openai_tts --host 127.0.0.1 --port 8088`
- ⚠️ **Windows の curl で `-d '{...日本語...}'` を直書きすると `400 There was an error parsing the body`**
  （コードページで化ける）。JSON は UTF-8 ファイルに書いて `--data-binary @req.json` で送る（[実測:黒子]）

```python
from openai import OpenAI

client = OpenAI(base_url="http://localhost:8088/v1", api_key="not-used")
response = client.audio.speech.create(
    model="irodori-tts",
    voice="none",  # voices/ 内のファイル名。キャプション生成なら "none"
    input="黒子、引き継ぎ完了したよ。よろしくね。",
    response_format="wav",
    # v5: caption は廃止（400）。声は voice_caption、話し方は style_caption
    extra_body={"irodori": {"voice_caption": "落ち着いた知的な女性の声。", "style_caption": "淡々とした丁寧な口調。"}},
)
response.stream_to_file("output.wav")
```

## 5. 検証結果

| 項目 | 値 | 札 |
|---|---|---|
| 生成時間（モデルロード後） | 約 1.5〜1.7 秒（トークナイズ ~1.3ms / 尺予測 ~245ms / Diffusion ~1080ms / デコード ~107ms / 透かし ~91ms） | [実測:Anti2.0] |
| VRAM 使用量 | 約 4.5GB / 16GB | [実測:Anti2.0] |
| API 疎通 | `/v1/audio/speech` から WAV 取得（48kHz） | [実測:Anti2.0] [実測:黒子] |
| 起動時間 | `/health` が 200 になるまで ~20 秒（runtime load 23.3s、preload=true） | [実測:黒子] |
| 生成時間（API 往復） | 初回 2.6 秒 / 2 回目 1.18 秒（4.2 秒の音声、caption 指定・参照音声なし） | [実測:黒子] |
| VRAM 使用量（黒子） | 待機 3.5GB → 生成後 4.2GB（`nvidia-smi`） | [実測:黒子] |

生成済みファイル（聴取確認用）:
- `<Dev>\Irodori-TTS\outputs\test_voicedesign.wav`（女性 VoiceDesign）
- `<Dev>\Irodori-TTS\outputs\test_emoji_emotion.wav`（絵文字タグ `🤭` / `😮‍💨` による感情制御）
- `<Dev>\Irodori-TTS-Server\test_api_output.wav`（API 経由・Anti2.0）
- `<Dev>\Irodori-TTS-Server\test_api_output_kuroko.wav`（API 経由・黒子。`*.wav` は gitignore）

## 6. MyAE_Dashboard 登録（未実施）

- 種別: 基盤ツール（`internal`）
- slug: `'internal-irodori-tts': 'Irodori-TTS — 音声合成基盤'`（`MyAE_Dashboard/lib/projects.mjs`）
- ルート: `<Dev>\Irodori-TTS-Server`（`.env`・API・盤面連携の主戦場はこちら。本体は依存として参照）
- slug 追加後は `node <Dev>/MyAE_Dashboard/scripts/sync-fresh.mjs <repo ルート>` で再起動なしに同期できる

## 7. v5-Small への更新（2026-12-08・黒子）

| 項目 | 前 | 後 |
|---|---|---|
| モデル | `Aratako/Irodori-TTS-v4.1-Small` | `Aratako/Irodori-TTS-v5-Small`（MIT＋倫理上の制限・約 1.19B・重み 4.75GB・HF snapshot `3cb234a`） |
| 本体 | `ace0bf8` | upstream `8761685` を merge → `9dc58fb`、WebUI の向け直し `52aec59` |
| Server | `3e1d607` | upstream `28e9695` を merge → `3673cf8` |
| 依存 | torch 2.10.0+cu128 | 同じ。変わったのは sentencepiece 0.2.2 → 0.2.3 だけ（`uv sync --extra cu128`） |

- **merge**: 両 repo とも衝突は `uv.lock` だけ。upstream 側を採って `uv lock` で再解決。sentencepiece>=0.2.0・Python 3.12 は
  upstream も同じ形になったので、3.1・3.3 の手当ては差分として残らない。Server のローカル参照（3.2）はそのまま
- **API の破壊的変更**: `irodori.caption` は **400**
  （`caption is not supported by Irodori-TTS v5. Use voice_caption ... and style_caption ...`）**[実測:黒子]**。
  `cfg_scale_caption`・`max_caption_len` も同じく 400 になる（`app.py` の `REMOVED_OPTIONS` を読んだだけ・送ってはいない）。
  声の説明は `voice_caption`（参照音声とは併用不可）、話し方は `style_caption`。絵文字は制御トークンでなくなり、
  `[calm, warm]` のような自由タグと `<whisper>…</whisper>` などのスコープタグに置き換わった
- **v4 系の重みは読まない。** `.env` で v4.1 に戻すことはできない。戻すときは下の手順
- 既定の `chunk_min_chars` は 80 → 150、1 回の生成の上限は 60 秒（チェックポイントの値）

### 実測（RTX 5070 Ti・bf16・ComfyUI 8188 が同時に 11.4GB を握った状態）

| 項目 | 値 | 札 |
|---|---|---|
| 起動 | runtime load 77 秒（重みの初回ダウンロード込み） | [実測:黒子] |
| VRAM | 起動後 allocated 3.0GB / reserved 3.5GB（ログ）。nvidia-smi で 11.4GB → 14.8GB（+3.4GB） | [実測:黒子] |
| `ashi`・B10・seed 1234 | 200・音声 3.36 秒・往復 7.9 秒（初回。v4.1 は 4.44 秒） | [実測:黒子] |
| `ashi`・`[calm, warm]` 付き | 200・音声 3.52 秒・往復 3.6 秒 | [実測:黒子] |
| `none`・`voice_caption`・`<whisper>` | 200・音声 3.60 秒・往復 2.6 秒 | [実測:黒子] |
| 形式 | `pcm_s16le, 48000, mono`（ffprobe） | [実測:黒子] |
| 頭と尻の無音 | 頭 約 0.25 秒（v4.1 は 0.4〜0.8 秒）。尻は −45 dB 以下が 0.2 秒に満たないが、最後の 50ms は平均 −72 dB まで減衰していて**切れてはいない**（v4.1 の B10 は −78 dB） | [実測:黒子] |
| WebUI | `uv run --no-sync python gradio_app.py --help` が通る（起動して画面を開くのは未確認） | [実測:黒子] |

### 戻し方（v4.1 へ）

1. 両 repo で merge commit を `git revert -m 1`（本体は先に `52aec59` を revert してから `9dc58fb`、Server は `3673cf8`）
2. 両 repo で `uv sync --extra cu128`（Server は `--reinstall-package irodori-tts` も）
3. `.env` の `IRODORI_HF_CHECKPOINT` を `Aratako/Irodori-TTS-v4.1-Small` に戻す（重みは HF キャッシュに残してある）

## 8. 経緯

- 当初の分担は「Anti2.0 が設計書まで、黒子が導入」だったが、Anti2.0 が導入まで先行した。
  2026-09-14 に黒子がこの文書を規約（`<Dev>` 表記・repo は名前で・確信度の札）に合わせて改稿し、
  `<Dev>` 直下にあった `irodori-tts-install-spec.md` をここへ移した
- 両 repo は当初 `Aratako/*` の直 clone だった。push 先を持たせるため 2026-09-14 に `ueyama9971/*` へ fork し、
  `origin` を fork、`upstream` を Aratako に付け替えた
