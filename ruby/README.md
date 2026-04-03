# Ruby/Rails を仕様レベルで理解する学習教材

この `ruby` ディレクトリは、Ruby の言語仕様と Rails の内部動作を
「公式ドキュメントと実行結果を照らし合わせながら」学ぶための教材です。

プログラミング初心者でも、以下の基本概念を1つずつ確認しながら進められます:
- **変数**: データを入れる箱（例: `name = "Taro"`）
- **メソッド呼び出し**: オブジェクトに対する命令（例: `"hello".upcase`）
- **戻り値**: メソッドが返す結果（例: `"HELLO"`）

わからない用語が出てきたら、各ファイル冒頭の「公式リンク」セクションで公式ドキュメントを確認してください。

## 事前準備

### 必須

```bash
rbenv exec ruby -v
```

期待値:
- `ruby 3.3.x` が表示される

補足:
- このディレクトリには `.ruby-version` (`3.3.11`) を配置済み
- `ruby -v` が `2.6.x` になる場合は `rbenv exec ruby -v` を使う

### Rails 内部章（Week8-12）を実行する場合のみ必須

依存関係は `gem install` の直接実行ではなく、Bundler で固定して導入します。

```bash
cd ruby
bundle install
cat Gemfile.lock
```

## 使い方

各ファイルを以下の手順で進めてください:

1. **読む**: `.rb` ファイルを上から順に読む
2. **調べる**: わからない用語があれば「公式リンク」セクションの URL を開いて確認
3. **実行する**: ターミナルでファイルを実行（実行方法は下記の「実行例」を参照）
4. **確認する**: コード内の `expected` コメントと実際の実行結果が一致するか確認
5. **テストする**: 最後の「理解チェック」3問に自分の言葉で回答できるか確認

実行例:

```bash
rbenv exec ruby ruby/week1_2_ruby_basics/01_control_expressions.rb
```

## 収録内容

### Week0: 環境と実行導線
- `week0_setup/01_environment_irb_oneliner.rb`

### Week1-2: Ruby 基礎文法
- `week1_2_ruby_basics/01_control_expressions.rb` (新規)
- `week1_2_ruby_basics/02_methods_and_calling.rb` (新規)
- `week1_2_ruby_basics/03_operators_and_precedence.rb` (新規)
- `week1_2_ruby_basics/04_collections_and_enumerable.rb`
- `week1_2_ruby_basics/05_scope_class_module_exception.rb`
- `week1_2_ruby_basics/06_debugging_output_and_tips.rb`

### Week3-5: オブジェクトモデルと仕様理解
- `week3_5_ruby_spec_mind/00_object_model.rb` (Week1 から移動)
- `week3_5_ruby_spec_mind/00a_method_visibility.rb` (新規)
- `week3_5_ruby_spec_mind/01_blocks_proc_lambda.rb`
- `week3_5_ruby_spec_mind/02_method_lookup_and_eigenclass.rb`
- `week3_5_ruby_spec_mind/03_method_missing_and_metaprogramming.rb`
- `week3_5_ruby_spec_mind/04_open_class_monkey_patch_refinements.rb`
- `week3_5_ruby_spec_mind/05_default_keyword_splat_args.rb`
- `week3_5_ruby_spec_mind/06_vm_gc_objectspace.rb`

### Week4: 実務必須トピック
- `week4_practical_essentials/01_thread_mutex_queue.rb` (新規)
- `week4_practical_essentials/02_encoding_and_string.rb` (新規)
- `week4_practical_essentials/03_io_and_file.rb` (新規)
- `week4_practical_essentials/04_regexp.rb` (新規)
- `week4_practical_essentials/05_pattern_matching.rb` (新規)

### Week6-7: 試験重要論点
- `week6_7_exam_drills/01_load_require_object_id.rb`
- `week6_7_exam_drills/02_ractor_fiber_scheduler.rb`
- `week6_7_exam_drills/03_catch_throw_numbered_heredoc.rb` (新規)
- `week6_7_exam_drills/04_eval_and_instance_variable_get.rb` (新規)
- `week6_7_exam_drills/05_stdlib_time_date_singleton_forwardable.rb` (新規)
- `week6_7_exam_drills/06_runtime_globals_and_constants.rb` (新規)

### Week8-12: Rails 内部理解
- `week8_12_rails_internals/01_rails_internals_map.rb`

## Ruby資格（Silver→Gold）学習ロードマップ

この教材は、Ruby技術者認定試験の学習順にも対応できるように構成しています。  
試験の概要と出題範囲は公式ページを参照してください。

- 公式: [Ruby技術者認定試験](https://www.ruby.or.jp/ja/certification/examination/)

### Step 1: Silver 合格まで

1. Week0（実行環境）
2. Week1-2（基礎文法）
3. Week3-5 のうち基礎寄りトピック
   - `00_object_model.rb`
   - `01_blocks_proc_lambda.rb`
   - `02_method_lookup_and_eigenclass.rb`（まず前半の探索順を優先）
4. Week4 のうち Silver 直結
   - `04_regexp.rb`
   - `05_pattern_matching.rb`

目安: 「基礎文法 + 主要組み込みクラス + オブジェクト指向の基礎」を説明できる状態。

### Step 2: Gold 合格まで

1. Week3-5 を完走
   - `00a_method_visibility.rb`
   - `03_method_missing_and_metaprogramming.rb`
   - `04_open_class_monkey_patch_refinements.rb`
   - `05_default_keyword_splat_args.rb`
   - `06_vm_gc_objectspace.rb`
2. Week4 を完走
   - `01_thread_mutex_queue.rb`
   - `02_encoding_and_string.rb`
   - `03_io_and_file.rb`
3. Week6-7（試験重要論点）

目安: 「可視性/メタプログラミング/Refinements/Enumerator/Regexp/実行モデル」をコードで説明できる状態。

### 受験前の Ruby 3.1.x 整合チェック（必須）

公式試験の対象バージョンは Ruby 3.1.x です。  
この教材の既定実行環境（3.3.11）で一通り完了した後、受験前に次を実行してください。

```bash
cd ruby
RBENV_VERSION=3.1.6 rbenv exec ruby -v
RBENV_VERSION=3.1.6 rbenv exec ruby ruby/week6_7_exam_drills/03_catch_throw_numbered_heredoc.rb
RBENV_VERSION=3.1.6 rbenv exec ruby ruby/week6_7_exam_drills/04_eval_and_instance_variable_get.rb
RBENV_VERSION=3.1.6 rbenv exec ruby ruby/week6_7_exam_drills/05_stdlib_time_date_singleton_forwardable.rb
RBENV_VERSION=3.1.6 rbenv exec ruby ruby/week6_7_exam_drills/06_runtime_globals_and_constants.rb
```

`RBENV_VERSION=3.1.6` が未導入の場合:

```bash
rbenv install 3.1.6
```

### 学習時の運用ルール（資格対策向け）

- 1ファイルごとに「実行結果の予測 → 実行 → 差分メモ」を残す
- `理解チェック` の3問は必ず自力で再回答する
- 週末に60分のミニ実装（テスト付き）を1本実施する
- Silver 合格後に Gold 範囲へ進む（段階学習）

## 理解度の目安（全ファイル共通）

各ファイルを学習後、以下ができれば次に進んで大丈夫です:

- **公式ドキュメントの理解**: 公式ドキュメントの該当箇所を読んで、自分の言葉で説明できる
- **出力の予測**: コードを見て、実行結果を見なくても主要な出力を予測できる
- **理解チェックの回答**: 最後の理解チェック3問に、具体的なコード例を示しながら回答できる

## 仕様カバレッジ

- 基礎文法: `control_expressions/methods/operators/precedence`
- コレクション: `Array/Hash/Enumerable/Enumerator`
- オブジェクトモデル: `class/superclass/object_id/singleton_class`
- メソッド探索: `prepend/include/super/method_missing/visibility`
- 実行モデル: `Proc/lambda/block/closure`
- 並行処理: `Thread/Mutex/Queue/Fiber/Ractor`
- 実務必須: `Encoding/IO/File/Regexp/pattern_matching`
- ファイルロード: `require/load/require_relative/$LOADED_FEATURES`
- VM とメモリ: `RubyVM::InstructionSequence/GC.stat/ObjectSpace`
- 試験文法（Gold）: `catch/throw/numbered parameters/heredoc`
- メタプログラミング補強: `eval/instance_variable_get`
- 標準添付ライブラリ: `time/date/singleton/forwardable`
- 実行環境: `RUBY_VERSION/RUBY_PLATFORM/RUBY_ENGINE/__FILE__/__LINE__/$LOAD_PATH`
- Rails 内部: `ActiveRecord::Relation/to_sql/ActionController::Parameters/Rack middleware`

## 章ごとの実行コマンド

- Week0: `rbenv exec ruby ruby/week0_setup/01_environment_irb_oneliner.rb`
- Week1-2: `rbenv exec ruby ruby/week1_2_ruby_basics/01_control_expressions.rb`
- Week3-5: `rbenv exec ruby ruby/week3_5_ruby_spec_mind/00_object_model.rb`
- Week4: `rbenv exec ruby ruby/week4_practical_essentials/01_thread_mutex_queue.rb`
- Week6-7: `rbenv exec ruby ruby/week6_7_exam_drills/01_load_require_object_id.rb`
- Week8-12: `rbenv exec bundle exec ruby ruby/week8_12_rails_internals/01_rails_internals_map.rb`
