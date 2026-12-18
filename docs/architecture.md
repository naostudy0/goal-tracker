# 技術設計案

## 選定と責務

まず Android 版を作る。将来 iOS 版を作るときにも計算処理と画面を共通化できるよう、Flutter / Dart と Material 3 を第一候補とする。Android 版だけを長く運用する場合は Kotlin / Compose も候補になる。採用するバージョンや端末での動作は、依存関係を追加する前に小規模な試作で確認する。

| 領域 | 技術の候補と選ぶ際の考慮点 |
|---|---|
| 永続化 | 日付範囲での検索、テーブル間の整合性の確保、一括更新、変更の監視には SQLite + Drift を使う案。SQL を直接使う構成に比べ、コード生成の手間がかかる。JSON は移行用とする |
| 状態 | Riverpod をコード生成なしで導入する案。DB と時計の差し替え、複数画面の購読に使う。局所的なフォーム入力は Widget 内に置く |
| 遷移 | 3タブと詳細・入力シートは Navigator で開始。外部リンクや複雑な復帰経路が必要になれば go_router を再検討 |
| 描画 | 目標までの残りを示すグラフを fl_chart で試作する。ラベルの重なり、日数による見え方、依存関係を追加する負担を確認する。計算処理は描画に使う日付と値だけを返す |
| ファイル | OS の保存・選択機能を薄いアダプタに隔離。ローカル保存とキャンセルが実機で動くことを選定条件にする |

## コードの置き場所

```text
lib/
  app/                 起動、テーマ、タブ、依存の組み立て
  data/                Drift 定義、移行、GoalRepository、ファイル操作
  domain/              目標・記録の型、入力検証、進捗計算、日付範囲
  features/
    dashboard/         カード、一覧用 provider
    goals/             作成、詳細、目標編集
    entries/           入力シート、履歴
    backup/            変換、検証、復元手順、設定画面
test/                  lib と同じ単位でテスト
integration_test/      一時 DB を使う端末シナリオ
```

Laravel に置き換えると Repository は取得・保存をまとめるクラス、provider は依存を解決しつつ変更を画面に届ける役割。Future は保存など一度の完了、Stream は保存後も届く一覧の更新に使う。Widget の再構築中に書き込みを始めない。

入力 → 保存処理 → domain 検証 → Repository が一括書込 → Drift の監視結果 → provider が基準日と合わせて純粋関数で再集計 → 画面更新。日付が変わる時とアプリ復帰時にも基準日を更新する。ホームは対象目標をまとめて取得し、詳細だけがグラフ系列を生成。DB 行の型は data 内で変換し、計算に Flutter や DB を持ち込まない。

## 論理スキーマ

各表の id は端末で生成する一意の文字列。暦日は YYYY-MM-DD、操作時刻は UTC。? は省略可。各子表の goal_id は goals を参照する。

| 表 | 主な列 | 制約・意味 |
|---|---|---|
| goals | id, title, description?, reason?, starts_on, ends_on?, closed_on?, achieved_on? | closed_on は最終対象日、achieved_on は手動判定専用 |
| metrics | id, goal_id, label, kind, unit?, scale, position, retired_on? | number / minutes / check / text。数値は小数桁数を固定。廃止後も過去行を読める |
| rules | id, goal_id, metric_id?, kind, comparator?, target?, deadline?, effective_on, revision, created_at | 目標ごとに revision 一意。初版は開始日から有効。manual のみ指標なし |
| entries | id, goal_id, occurred_on, recorded_at, updated_at, note? | 1回の入力。編集で recorded_at を変えない |
| entry_values | goal_id, entry_id, metric_id, amount?, checked?, body? | 主キー (entry_id, metric_id)。3値のうち1つのみ設定。checked は 0/1 |

goals 1 → 多 metrics / rules / entries。entries 1 → 多 entry_values ← 1 metrics。entries と metrics に各 UNIQUE(goal_id,id) を設け、値と判定から複合外部キーで別目標の指標混入を防ぐ。外部キー検査を有効化。entries(goal_id, occurred_on, recorded_at)、rules(goal_id, effective_on, revision)、entry_values(metric_id, entry_id) に索引を置く。

- amount は整数。例として scale=1 の 65.2 kg は 652。target も同じ尺度。時間は整数分。桁超過・範囲外は拒否。空欄は値行なし、0 は値。最低1項目または空白以外のメモが必要。
- sum は数値・分、latest は数値・分、daily はチェック。manual は指標に依存しない。集計関数は合計・最新・日別状態を返し、判定関数が条件を適用する。latest の現在値と過去の到達有無は別々に求める。daily の訂正期間は保存時にも検証する。表示は判定別の既定値から選ぶ。汎用設定表は作らない。
- 同じチェック項目は同日1件。日付と指標を結合検索し、書込トランザクション内で重複を防ぐ。再タップは既存値の更新。日付移動の衝突は拒否。解除時は他の項目やメモを保持し、空になった入力だけ削除する。
- 記録後は開始日、指標の型・単位・桁、判定種別と参照先を固定する案。終了日の短縮や終了操作で既存記録・判定日・適用日が範囲外になる場合は拒否。目標の明示削除のみ関連データごと一括削除する。

### 目標値・期限の履歴

目標値または期限の変更時は両方を含む rules を追記する。deadline はその版の期限。goals.ends_on は現行版と同じトランザクションで更新し、復元時にも一致を検査する案。適用日は当日と仮定する。基準日以前で (effective_on, revision) が最大の行を使う。同日内も全版を保存し、日別表示は最終版を採用する。目標開始日からの実績は版をまたいで合算する。変更は期間内に限る案。

例として10日間で100回を4日目に150回へ変更し、3日目まで25回、4日目に10回なら、3日目の残量は75回、4日目は115回。グラフでは各版の目標値と期限から理想線を再現し、選択した版だけを異なる線種などで表示する。表示の切替で実績や判定は変えない。

## F7 のファイル契約案

DB の移行番号と JSON の `formatVersion` は別々に管理する。ファイルには UTF-8 で JSON オブジェクトを1つ保存する。各配列の要素には上表の全列を含め、数値の精度を保つ。実績から計算できる集計値などは含めない。空のバックアップを例にすると、次のようになる。

```json
{"formatVersion":1,"exportedAt":"2027-01-01T00:00:00Z","goals":[],"metrics":[],"rules":[],"entries":[],"entryValues":[]}
```

1. 読取トランザクションで一貫した全件を取得。平文には体重・自由記述も含む旨を案内し、利用者が保存先を選ぶ。端末内だけのコピーでは紛失に備えられない。
2. 復元はサイズ制限を設けて別領域で解析。既知の旧版は順に変換。未知版、欠落、ID重複、参照切れ、型・日付・履歴・同日チェック違反を全件検査し、不正なら書込前に中止。エラーには項目位置だけを示す。
3. 現在と復元後の件数を比較表示。空データも警告。現在分の退避を案内し、明示確認後に書込を排他化。確認中に現状が変われば再確認。子から削除し親から挿入、制約と件数を検証して一括確定。失敗はロールバック。成功後に画面の購読を更新。
4. DB 更新は旧版ごとの架空 fixture から順に移行し、失敗時の自動初期化は禁止。復元は全置換を提案し、重複解決が必要な部分統合は延期する。
