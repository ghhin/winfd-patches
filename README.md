# WinFD β627 非公式パッチ

WinFD 1.05b Build 627 用の累積修正パッチです。最新の修正版は **p5** です。修正内容と検証結果は [変更履歴](CHANGELOG.md) を参照してください。

## 対象ファイルの入手

WinFD β版ダウンロードページのURIは `https://www.starseed.ne.jp/winfd/beta/index.html` です。ブラウザーのアドレス欄に貼り付け、**1.05b Build 627** の自己解凍ファイル `wfd_b627.exe` を入手して展開してください。パッチの対象は展開された未修正の `WinFD.exe` です。

## ドラッグ＆ドロップで適用

1. このリポジトリを **Code → Download ZIP** でダウンロードし、展開します。
2. WinFDを終了し、未修正の実行ファイルを `Apply-WinFDPatch.cmd` にドラッグ＆ドロップします。
3. 元ファイルと同じフォルダに `WinFD_b627-patched-r5.exe` が生成されます。
4. 現在の実行ファイルをバックアップしてから修正版を使います。「ヘルプ(H) → バージョン情報(A)」で `Version 1.05b 627 p5` と表示されれば適用済みです。

## コマンドラインで適用

リポジトリのZIPを展開し、`Apply-WinFDPatch.ps1` があるフォルダでPowerShellを開きます。WinFDを終了し、`-Source` に展開済みの未修正 `WinFD.exe` のパスを指定して実行します。

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\Apply-WinFDPatch.ps1" -Source "C:\WinFD\WinFD.exe"
```

元ファイルと同じフォルダに `WinFD_b627-patched-r5.exe` が生成されます。出力先を変える場合は、既存フォルダ内の新しいファイル名を `-Destination` に指定します。

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\Apply-WinFDPatch.ps1" -Source "C:\WinFD\WinFD.exe" -Destination "C:\WinFD\WinFD-p5.exe"
```

`-ExecutionPolicy Bypass` は、このコマンドで起動するPowerShellプロセスに適用されます。

パッチは入力と出力のSHA-256を確認し、元ファイルや既存の出力を上書きしません。実行ファイル本体は同梱していません。

| 対象 | SHA-256 |
| --- | --- |
| 未修正のβ627 | `3f8d9bc68911fb7995528444d2b693cd7ecd1e698072bd280af0c95db0e7f9b6` |
| 修正済みp5 | `56fe73591c4de25dc597ea28715ec3f41b4f4272f332c7ae3e5a8c7fd0743de4` |

## 利用上の注意

このパッチは、WinFD 1.05b Build 627向けの非公式パッチです。すべての環境での動作を保証するものではありません。適用前に元の実行ファイルと重要なデータをバックアップし、ご自身の判断と責任でご利用ください。コピーや削除の動作を確認する際は、まずテスト用のファイルでお試しください。
