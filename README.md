# Sequence Inspector

[![CI](https://github.com/light-suzuki/SequenceInspector/actions/workflows/ci.yml/badge.svg)](https://github.com/light-suzuki/SequenceInspector/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/light-suzuki/SequenceInspector?sort=semver)](https://github.com/light-suzuki/SequenceInspector/releases)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![GitHub Pages](https://img.shields.io/badge/demo-GitHub%20Pages-blue)](https://light-suzuki.github.io/SequenceInspector/)


A small offline DNA sequence inspector for Windows. It calculates sequence
length, GC content, ORF candidates, and common restriction sites entirely in the
browser. English and Japanese are included in the single HTML file.

Windows向けの小さなオフラインDNA配列確認ツールです。配列長、GC含量、ORF候補、
代表的な制限酵素サイトをブラウザ内だけで計算します。

## 短いDNA配列を手元で読み解く / Inspecting a short DNA sequence

1配列のORF候補と制限酵素の認識配列の開始位置（1始まり）を、ブラウザ内で一緒に確認できます。ORF探索は入力鎖の3フレームが対象です。逆鎖は逆相補配列で再解析してください。`GAATTC` に `EcoRI` または `ecori` を指定すると位置1を返します。登録済みの酵素で完全一致がなければ「なし」、未登録名なら「未登録の酵素」と表示します。GC含量はIUPAC塩基が取り得る範囲で表示します。例として `GCSN` は75–100%です。

Read forward-strand ORFs and 1-based recognition-site starts together in the browser. Run the reverse complement to examine the other strand. Enzyme names are case-insensitive. `GAATTC` gives position 1 for `EcoRI` and `ecori`. A supported enzyme without an exact match shows “None”; an unknown name shows “Unsupported enzyme”. GC% shows the possible range for IUPAC ambiguity, e.g. 75–100% for `GCSN`. [Worked examples and implementation](index.html)

## Requirements / 必要条件

- Windows 10 or 11
- Python 3 with either the `py` or `python` command
- A modern browser

No WSL, Node.js, BLAST, Primer3, genome download, or internet connection is
required after cloning.

## Install and start / 導入と起動

```powershell
git clone https://github.com/light-suzuki/SequenceInspector.git
cd SequenceInspector
.\start_windows.bat
```

The launcher selects the first free localhost port from 8765 through 8785,
verifies the HTTP response, then opens the browser. The chosen URL is printed in
the terminal and saved only in `.runtime\run.json`.

8765が使用中でも失敗せず、8765〜8785から空きポートを選んでHTTP応答確認後に開きます。
同じフォルダで再起動すると、すでに動いているサーバーを再利用します。停止時は
起動元フォルダ、プロセスID、実行ファイル、起動時刻を照合します。旧版の記録などで照合できない場合、
プロセスは停止せず警告を表示します。

Stop only the server started by this clone:

```powershell
.\stop_windows.ps1
```

## Use / 使い方

Paste a raw DNA sequence or a single FASTA record. Multiple FASTA records are
rejected to avoid joining unrelated sequences. The tool normalizes whitespace
and case locally. ORF candidates must contain at least 30 amino acids, excluding
the stop codon. Do not treat computed ORFs or restriction sites as experimental
validation.

DNA配列またはFASTAを1レコードずつ貼り付けます。無関係な配列の連結を防ぐため、
複数レコードは受け付けません。ORF候補は終止コドンを除いて30 aa以上です。
入力配列は外部へ送信されません。結果は実験前に必ず独立に確認してください。

## Verify / 検証

```powershell
.\start_windows.ps1
$state = Get-Content .runtime\run.json -Raw | ConvertFrom-Json
Invoke-WebRequest $state.url -UseBasicParsing
.\stop_windows.ps1
```

Contributors can also run the analysis regression tests on Windows, Linux, or
macOS with Node.js 22 or later (built-in modules only, no package installation):

```sh
node --test tests/sequence-inspector.test.mjs
```

These tests execute the inline script from `index.html` with small DOM stand-ins.
They cover calculation and validation behavior, not browser rendering or the
Windows launcher. Node.js is only needed for these tests, not to use the app.

## Clean removal / 完全削除

Run `stop_windows.ps1`, then delete the cloned folder. There are no global
dependencies, databases, virtual environments, or user-data folders created by
this project.

## Privacy, license, and contributors

Analysis is browser-only. No genome, sequence, accession, credential, personal
path, or result is bundled. MIT License. See [CONTRIBUTORS.md](CONTRIBUTORS.md).
