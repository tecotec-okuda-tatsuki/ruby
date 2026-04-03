# TeamBoard 24週間 学習ロードマップ（Rails公式準拠）

この計画は、Rails公式の一次情報（Doctrine / Guides / API docs）を土台にしています。  
「小さなサンプルを量産」ではなく、**1本のアプリを育てて理解を積み上げる**構成です。

## 先に固定する学習原則

- 思想を先に理解する（Doctrine）
- Rails標準を先に使う（Omakase）
- 命名規約と暗黙ルールを味方にする（CoC）
- 1本の `TeamBoard` を作り直さず拡張する
- 迷ったら `Guides -> API docs -> log -> source` で確認する

## 到達目標

- 初級: scaffoldなしでCRUDを作れる
- 中級: 認証・テスト・非同期・API・セキュリティを運用できる
- 上級: 初期化、Zeitwerk、Rack、Instrumentation、AR APIを説明できる

## フェーズ構成

### Ruby仕様ブート（開始前14日）: Railsを読むための言語基礎
- 公式RDocを毎日1トピック読む（methods / keyword / block / forwarding / exceptions / Proc / Thread）
- `keyword引数`、`block引数`、`...`による引数委譲を説明できる
- 例外制御（`begin/rescue/ensure/retry`）と `lambda/non-lambda` の差を説明できる
- Thread/Mutex/Queue の最小サンプルを実行し、競合回避を説明できる

### Phase 0（3日）: 思想と環境
- Ruby/Railsインストールと `rails new teamboard`
- Doctrineの5項目を自分の言葉で要約
- `config/application.rb`, `config/routes.rb` の役割を説明

### Phase 1（1〜4週）: MVC/REST骨格
- Project/Taskを作って nested routes に変更
- Active Record関連（association/validation/query/migration制約）を体得
- migrationで `foreign_key` / `index` / `null制約` を明示
- 更新系処理で `transaction` を使い、競合画面で `lock_version` を有効化
- render/redirect/flash の使い分けを理解
- scaffoldなしで Comment CRUD を実装

### Phase 2（5〜10週）: 実務機能
- 認証（session + has_secure_password）
- 権限（admin namespace）
- Action Mailer + Active Job（Rails 8前提）
- Active Storage
- 検索/並び替え/ページング
- API controller分離（JSON責務の明確化）

### Phase 3（11〜16週）: 品質
- model/request/system test
- Securityチェック（認可漏れ・XSS・CSRF・session fixation・HTTPヘッダ・依存関係脆弱性）
- fragment caching と計測
- Action Cableでリアルタイム化

### Phase 4（17〜24週）: 障害対応・運用・内部仕様
- Debugging Rails（`debugger` / logger / `Rails.error.report`）
- 本番運用（Puma threads/workers, YJIT, memory allocator, 負荷比較）
- Configuring / Initialization
- Autoloading（Zeitwerk）
- ActiveRecord::Base API読解
- Rack境界とmiddleware
- Instrumentationで観測

## 毎日のif-then運用ルール

- if 新機能を追加する then `routes -> controller -> view -> model`
- if DB変更が必要 then migrationを先に書き、`foreign_key`/`index`/`null制約`を定義して `schema.rb` を読む
- if 更新系処理を作る then `transaction` を付け、競合可能性がある画面は `lock_version` を有効化する
- if SQLが多い then logを見て `includes` を検討
- if controllerが肥大化 then service objectへ分離
- if callbackが増えた then 残す理由を明文化、無ければservice/jobへ移す
- if Jobを追加する then `idempotency` を考慮し、`enqueue_after_transaction_commit` を有効化する
- if 認証を実装する then ログイン成功時に `reset_session` を実行する
- if controllerを作る then Strong Parameters を専用メソッドへ分離する
- if 障害調査を行う then `debugger` 停止 -> logger確認 -> `Rails.error.report` の順で記録する
- if 挙動が不明 then GuidesとAPI docsで一次情報確認

## フェーズ合格条件（数値）

- Phase 1合格条件
  - migrationで `foreign_key` と `index` を全関連テーブルに定義
  - `request test` 3本以上
  - N+1検知 0 件（Bullet or ログ確認）
- Phase 2合格条件
  - `job test` 3本以上
  - `enqueue_after_transaction_commit` の設定確認
  - APIエンドポイントを `request test` 3本以上で保証
- Phase 3合格条件
  - `model/request/system` を各3本以上
  - `Brakeman` High 0件
  - session fixation対策テスト 1本以上
- Phase 4合格条件
  - `debugger` / logger / `Rails.error.report` を使った障害演習 1件以上
  - 本番相当構成（Puma + YJIT + allocator）で同一シナリオを2回以上計測
  - 計測差分をREADMEまたは運用メモに記録

## 一次情報

- <https://rubyonrails.org/doctrine>
- <https://guides.rubyonrails.org/getting_started.html>
- <https://guides.rubyonrails.org/routing.html>
- <https://guides.rubyonrails.org/active_record_basics.html>
- <https://guides.rubyonrails.org/active_record_migrations.html>
- <https://guides.rubyonrails.org/active_record_querying.html>
- <https://guides.rubyonrails.org/action_controller_overview.html>
- <https://guides.rubyonrails.org/layouts_and_rendering.html>
- <https://guides.rubyonrails.org/action_mailer_basics.html>
- <https://guides.rubyonrails.org/active_job_basics.html>
- <https://guides.rubyonrails.org/action_cable_overview.html>
- <https://guides.rubyonrails.org/api_app.html>
- <https://guides.rubyonrails.org/testing.html>
- <https://guides.rubyonrails.org/security.html>
- <https://guides.rubyonrails.org/caching_with_rails.html>
- <https://guides.rubyonrails.org/configuring.html>
- <https://guides.rubyonrails.org/initialization.html>
- <https://guides.rubyonrails.org/debugging_rails_applications.html>
- <https://guides.rubyonrails.org/error_reporting.html>
- <https://guides.rubyonrails.org/tuning_performance_for_deployment.html>
- <https://guides.rubyonrails.org/autoloading_and_reloading_constants.html>
- <https://guides.rubyonrails.org/active_support_instrumentation.html>
- <https://api.rubyonrails.org/classes/ActiveRecord/Base.html>
