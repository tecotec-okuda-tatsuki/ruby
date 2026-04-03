# Rails 学習サンプル（初学者から内部仕様まで）

この `rails` ディレクトリは、`ruby` ディレクトリと同じ方針で作った  
**「実行しながら、思想から内部仕様まで理解する教材」** です。

最重要方針は、Rails公式の一次情報に沿って学ぶことです。

## まず最初に読むファイル

- `00_rails_philosophy.rb`
- `week0_ruby_spec_boot/01_methods_exceptions_proc_thread.rb`

Railsの思想（Doctrine）を理解してから技術に入ると、  
「なんでこの書き方？」が「だからこう書く」に変わります。

## 収録サンプル

### Rails前14日: Ruby仕様ブート
- `week0_ruby_spec_boot/01_methods_exceptions_proc_thread.rb`

### Week1-4: 基本骨格（MVC / REST / Routing / AR）
- `week1_4_foundations/01_mvc_rest_routing.rb`

### Week5-10: 実務機能（認証 / Mailer / Job / API）
- `week5_10_practical/01_auth_mailer_job_cable_api.rb`

### Week11-16: 品質（テスト / セキュリティ / キャッシュ / Cable）
- `week11_16_quality/01_testing_security_cache.rb`

### Week17-24: 障害対応・運用・内部仕様
- `week17_24_internals/01_init_autoload_instrument.rb`
- `week17_24_internals/02_debug_error_reporting_operations.rb`

## 使い方

```bash
ruby rails/00_rails_philosophy.rb
ruby rails/week0_ruby_spec_boot/01_methods_exceptions_proc_thread.rb
ruby rails/week1_4_foundations/01_mvc_rest_routing.rb
ruby rails/week5_10_practical/01_auth_mailer_job_cable_api.rb
ruby rails/week11_16_quality/01_testing_security_cache.rb
ruby rails/week17_24_internals/01_init_autoload_instrument.rb
ruby rails/week17_24_internals/02_debug_error_reporting_operations.rb
```

## 学習ルール（重要）

- 途中でサンプルを作り直さず、1本の `TeamBoard` を育てる
- 新機能追加時は `routes -> controller -> view -> model` の順で考える
- DB変更時は migration を先に書き、`foreign_key/index/null制約` と `schema.rb` 差分を確認
- 更新系は `transaction` を前提にし、競合画面は `lock_version` で保護
- ジョブは `enqueue_after_transaction_commit` と冪等性を前提に設計
- Railsの挙動が読めないときは `Guides -> API docs -> log -> source` の順で確認

## 一次情報リンク（Rails公式）

- [Rails Doctrine](https://rubyonrails.org/doctrine)
- [Getting Started with Rails](https://guides.rubyonrails.org/getting_started.html)
- [Rails Routing from the Outside In](https://guides.rubyonrails.org/routing.html)
- [Active Record Basics](https://guides.rubyonrails.org/active_record_basics.html)
- [Active Record Migrations](https://guides.rubyonrails.org/active_record_migrations.html)
- [Active Record Query Interface](https://guides.rubyonrails.org/active_record_querying.html)
- [Action Controller Overview](https://guides.rubyonrails.org/action_controller_overview.html)
- [Layouts and Rendering in Rails](https://guides.rubyonrails.org/layouts_and_rendering.html)
- [Action Mailer Basics](https://guides.rubyonrails.org/action_mailer_basics.html)
- [Active Job Basics](https://guides.rubyonrails.org/active_job_basics.html)
- [Action Cable Overview](https://guides.rubyonrails.org/action_cable_overview.html)
- [Using Rails for API-only Applications](https://guides.rubyonrails.org/api_app.html)
- [Testing Rails Applications](https://guides.rubyonrails.org/testing.html)
- [Securing Rails Applications](https://guides.rubyonrails.org/security.html)
- [Caching with Rails](https://guides.rubyonrails.org/caching_with_rails.html)
- [Configuring Rails Applications](https://guides.rubyonrails.org/configuring.html)
- [The Rails Initialization Process](https://guides.rubyonrails.org/initialization.html)
- [Debugging Rails Applications](https://guides.rubyonrails.org/debugging_rails_applications.html)
- [Error Reporting in Rails Applications](https://guides.rubyonrails.org/error_reporting.html)
- [Tuning Performance for Deployment](https://guides.rubyonrails.org/tuning_performance_for_deployment.html)
- [Autoloading and Reloading Constants (Zeitwerk)](https://guides.rubyonrails.org/autoloading_and_reloading_constants.html)
- [Active Support Instrumentation](https://guides.rubyonrails.org/active_support_instrumentation.html)
- [ActiveRecord::Base API](https://api.rubyonrails.org/classes/ActiveRecord/Base.html)
