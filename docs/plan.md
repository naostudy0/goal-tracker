# 開発順序と検証計画

まず日々の記録を残し、ファイルに書き出して復元するまでの流れを試す。機能の細かい仕様は、それぞれの開発段階で決める。普段使いを始められるかは段階4で判断する。

| 段階 | 成果 | 終了条件 |
|---|---|---|
| 0 設計レビュー | [未決事項](decisions.md)と初版範囲を確認 | 機能の概要を共有し、実装開始の依頼を受ける |
| 1 小さな実機試作 | 累積目標1件の作成 → 入力 → 再起動 → 表示、ファイル往復、2本線の描画 | 機内モードで架空の目標を1件復元できることを確かめる。日本語表示と依存関係の互換性も確認し、SDK・依存ライブラリのバージョンと検査コマンドを記録する |
| 2 記録と退避 | F1〜F4・F6・F7。4条件の保存、履歴訂正、版管理 | 一時 DB で編集・削除・復元を繰り返しても元の入力と条件履歴が一致 |
| 3 日常利用 | F5、ホーム、クイック操作、残量グラフ | 下記の計算と操作例が通り、5つの利用例を入力できる |
| 4 配布前確認 | N1〜N3、更新手順、復旧手順 | テスト専用の Android 環境でオフライン利用、上書き更新、別の空環境への復元が成功 |

## 累積目標の試作を検証する

Flutter 3.50.3（Dart 3.14.3）で、目標1件の作成、今日の回数の記録、進捗の表示、SQLite を開き直した後の読み込みを検証する。回数は9桁以内の整数とし、開始日は作成時の端末の日付、期限は任意とする。

```sh
flutter pub get
dart run build_runner build
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

## 検証項目

実利用データや保存済みアップロードは参照しない。テスト専用の一時領域、注入した時計、Fake のファイル選択、作成した架空データを使う。この開発端末でのテスト画面の操作・撮影は [画面操作の規則](../AGENTS.md) に従う。

| 層 | 対象と期待結果 |
|---|---|
| Dart 単体 F5 | [10日100回](requirements.md)の例、[150回への変更](architecture.md)の例を確認。目標値・期限を複数回変更し、旧版の線を個別に隠しても実績は不変。初日＝期限日、超過、無期限、期限超過でゼロ除算や負の残量がない |
| Dart 単体 F3〜F5 | 初日実施、2日目空白、3日目朝なら1/2・連続0。2日目を実施に訂正すると2/2・連続2。未実施に直すと1/2・連続0。開始前は分母外。訂正期間外の変更は拒否 |
| Dart 単体 F2・F5 | 英語学習60分・会話10分でも手動判定は未達。測定65.2→64.9なら65以下を達成。さらに66.0を記録しても現在値66.0で達成済み |
| 一時 SQLite F1〜F6 | 別目標の項目混入、同日チェックの二重保存、期間短縮による孤立を拒否。2027年末から2028年2月29日までの目標が両年に出る |
| 復元 F7・N3 | 全表を出力し別の一時 DB に復元。出力時刻と順序を除き再出力が一致。未知版・壊れた参照・途中例外・取消で元データ不変。DB 移行と JSON 変換は別々に検証 |
| Widget F1〜F5・N2 | 初回作成、1タップ実施と取消、保存失敗後の再試行、日付変更時のカード更新、日本語拡大表示、明暗テーマを確認 |
| Android N1〜N3 | オフラインのまま作成・記録・訂正・再起動・ローカルファイル移行。更新前後で架空の目標件数と判定が一致 |

実装後の検査には、`dart format --output=none --set-exit-if-changed lib test`、`flutter analyze`、`flutter test` を使う予定。端末での試験はテスト専用ビルドで `flutter test integration_test` を実行する。

## Docker で Android ビルドを検証する

Docker を起動し、リポジトリのルートで開発用イメージを作る。Java、Flutter、Android SDK はコンテナ内に入る。Apple Silicon の Mac でも、Android の Linux 用ツールに合わせて `linux/amd64` を指定する。[Android SDK の利用条件](https://developer.android.com/studio#terms)に同意したうえで次を実行する。

```sh
image_id_file=$(mktemp)
if docker build --platform linux/amd64 \
  --build-arg ACCEPT_ANDROID_SDK_LICENSES=1 \
  --iidfile "$image_id_file" \
  -t goal-tracker-android:local docker; then
  export GOAL_TRACKER_ANDROID_IMAGE="$(cat "$image_id_file")"
  sh docker/android.sh --smoke
fi
rm "$image_id_file"
```

`GOAL_TRACKER_ANDROID_IMAGE` で、直前に作成したイメージの ID を指定する。`--smoke` を指定すると、コンテナ内で検証用の Flutter アプリを新規作成し、静的解析、テスト、デバッグ APK のビルドを実行する。

Goal Tracker 本体を検証するときは、Flutter プロジェクトのあるブランチで `sh docker/android.sh` を実行する。実行時に使ったイメージ ID が表示され、ビルドが成功すると一時ディレクトリに保存した `app-debug.apk` のパスも表示される。

画面を確認するときは、生成した APK をホスト側の Android エミュレータかテスト専用端末にインストールし、架空の目標を使って操作する。
