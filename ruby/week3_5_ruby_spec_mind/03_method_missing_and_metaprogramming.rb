# frozen_string_literal: true

# このファイルで学ぶこと:
# - method_missing と動的メソッド定義の基本パターンを確認する。
# なぜ学ぶか:
# - 動的ディスパッチは便利だが、respond_to? 整合を崩すと API 利用側が壊れるため。
# このファイルを終えるとできること:
# - respond_to_missing? と組み合わせて、安全な動的メソッドを実装できる。

require_relative "../common/output_helper"
extend LearnOutputHelper

# このファイル全体のテーマ: 動的ディスパッチ（method_missing）と動的定義を安全に使う。

# ------------------------------------------------------------
# 0) Week3-5 / method_missing and Metaprogramming
# ------------------------------------------------------------
section("Week3-5 / method_missing and Metaprogramming")

# ------------------------------------------------------------
# 1) 公式リンク
# ------------------------------------------------------------
# 仕様参照先を固定し、method_missing/Module API の定義へ戻るセクション。
section("公式リンク")
# method_missing の既定動作（NoMethodError）は BasicObject 側で定義される。
# 迷ったときは、必ずここに戻って正確な定義を確認してください。
# method_missing と respond_to_missing? はセットで実装することが重要です。
doc("https://docs.ruby-lang.org/en/3.3/BasicObject.html")
doc("https://docs.ruby-lang.org/en/3.3/Module.html")
doc("https://docs.ruby-lang.org/en/3.3/Object.html#method-i-define_singleton_method")
doc("https://api.rubyonrails.org/classes/ActiveModel/AttributeMethods/ClassMethods.html#method-i-define_attribute_methods")
doc("https://rubystyle.guide/#no-method_missing")

class DynamicConfig
  # 用語解説:
  # - **method_missing**: 存在しないメソッドが呼ばれたときに実行される特殊なメソッド(継承チェーンを辿った末に呼び出しメソッドが見つからなかった時、最終的に呼び出されるメソッド)
  # - **accessor**: オブジェクトの属性にアクセスするメソッド（getter/setter）
  #   - このクラスでは `config.app_name` / `config.retries` が getter accessor
  #   - setter accessor（`config.app_name = "..."` のような代入メソッド）は未実装
  # - **introspection**: オブジェクトの内部構造を調べる機能
  
  # data は設定キー（Symbol）を持つ Hash を受け取る。
  def initialize(data)
    # なぜ method_missing を使うのか:
    # method_missing()のタイミングでうまく拾い上げることで、未定義メソッドに対しても好きな処理を加えられる
    # 設定値は頻繁に追加されるため、すべてのキーに対してメソッドを定義すると
    # コードが膨大になり、保守が大変です。
    # method_missing を使うと、キーが増えても同じ書き方でアクセスできます。
    # 例: config.app_name、config.retries など
    
    @data = data  # 受け取った Hash をインスタンス変数に保存
  end

  def method_missing(name, *args, &block)
    # method_missing: 存在しないメソッドが呼ばれたときに実行される
    # name: 呼ばれたメソッド名
    # *args: 渡された引数（可変長）
    # &block: 渡されたブロック
    
    # 引数やブロックがある場合は想定外なので、親クラスの method_missing に委譲
    return super unless args.empty? && block.nil?

    key = name.to_sym  # メソッド名を Symbol に変換
    # ここで Hash の値を返すことで、未定義メソッドを「動的 getter accessor」として扱う
    # 例: config.app_name -> @data[:app_name], config.retries -> @data[:retries]
    return @data[key] if @data.key?(key)  # Hash にキーがあれば値を返す

    # キーが存在しない場合は、親クラスの method_missing に委譲
    # これにより NoMethodError が正しく発生する
    super
  end

  def respond_to_missing?(name, include_private = false)
    # respond_to_missing?: method_missing で対応できるメソッドを respond_to? で検出できるようにする
    # respond_to_missing?は、method_missingと組み合わせて使う重要なメソッド
    # 
    # なぜ必要か:
    # method_missing だけを定義すると、以下のような不整合が起きます:
    # - config.app_name は呼べる
    # - でも config.respond_to?(:app_name) は false を返す
    # 
    # respond_to_missing? を定義することで、この不整合を解消します。
    
    # include_private は respond_to? 呼び出し元から渡されるが、
    # この実装では private 公開方針を変えないため key 判定のみ行う。
    @data.key?(name.to_sym) || super
  end
end

# method_missing 実装と introspection（respond_to?）の整合性を確認するセクション。

# ------------------------------------------------------------
# 2) method_missing と respond_to_missing? の整合
# ------------------------------------------------------------
section("method_missing と respond_to_missing? の整合")
# 用語解説:
# - **respond_to?**: オブジェクトが特定のメソッドに応答できるかを調べるメソッド
# - **public_send**: メソッド名を Symbol で指定して呼び出すメソッド
#
# なぜこれを学ぶのか:
# method_missing だけ実装すると、実行できるのに `respond_to?` が false になる不整合が起きる。
# その不整合は動的呼び出しや型チェック系コードのバグ要因になる。
#
# 何を確認するか:
# - method_missing で定義した動的メソッドが、respond_to? でも正しく検出されること
# - 存在しないメソッドは、NoMethodError が正しく発生すること
#
# どう確認するか:
# `config.app_name` / `respond_to?` / `public_send` を順に実行し、
# 最後に未知キー呼び出しで NoMethodError が出ることを確認する。

config = DynamicConfig.new(app_name: "RubyMaster", retries: 3)
# このサンプルでの accessor:
# - getter accessor: `config.app_name`, `config.retries`
# - setter accessor: 未実装（`config.app_name = "NewName"` は NoMethodError）

# 1. 直接メソッドを呼び出す
result("config.app_name", config.app_name)

# 2. respond_to? で呼び出し可能かを確認
result("config.respond_to?(:retries)", config.respond_to?(:retries))

# 3. public_send でメソッドを動的に呼び出す
result("config.public_send(:retries)", config.public_send(:retries))

# 4. 存在しないキーを呼ぶと NoMethodError が発生
begin
  config.unknown_key
rescue NoMethodError => e
  result("config.unknown_key", e.class)
end

expected("config.respond_to?(:retries)", "true")
note("method_missing で super を呼ばないと、存在しないメソッドを握りつぶしてしまい、デバッグが困難になる")

# define_method で重複メソッドをデータ駆動で生成するセクション。

# ------------------------------------------------------------
# 3) define_method（動的メソッド定義）
# ------------------------------------------------------------
section("define_method（動的メソッド定義）")
# 用語解説:
# - **define_method**: 実行時にメソッドを動的に定義するメソッド
# - **メタプログラミング**: プログラムがプログラム自身を操作する技術
#
# なぜこれを学ぶのか:
# 似たようなメソッドをたくさん定義する場合、1つずつ書くと重複コードが増えます。
# define_method を使うと、ループで複数のメソッドを一度に定義でき、
# 新しい種類を追加するときもデータを変更するだけで済みます。
#
# 何を確認するか:
# - `%i[daily weekly monthly]` の各要素から `*_title` メソッドが生成されること
# - 生成メソッドの owner が Report であること
#
# どう確認するか:
# `report.daily_title` と `report.method(:daily_title).owner` を表示し、期待値を比較する。

class Report
  # %i[...] は Symbol の配列を作る記法（%i[daily weekly] は [:daily, :weekly] と同じ）
  %i[daily weekly monthly].each do |kind|
    # 文字列補間でメソッド名を作成: "daily_title", "weekly_title", "monthly_title"
    define_method("#{kind}_title") do
      # capitalize: 最初の文字を大文字にする（daily → Daily）
      "#{kind.to_s.capitalize} Report"
    end
  end
end

report = Report.new

# 動的に定義されたメソッドを呼び出す
result("report.daily_title", report.daily_title)

# メソッドの owner（定義されているクラス）を確認
result("report.method(:daily_title).owner", report.method(:daily_title).owner)

expected("owner", "Report")

# define_method 優先・method_missing 最小化の実務ルールを確認するセクション。

# ------------------------------------------------------------
# 3-1) 実務ベストプラクティス（2026）
# ------------------------------------------------------------
section("実務ベストプラクティス（2026）")
# 1次情報ベースの実装ルール:
# - Ruby Style Guide: method_missing の多用は避け、可能なら define_method を使う
#   (理由: backtrace・#methods・typo検知が悪化しやすい)
# - Rails ActiveModel::AttributeMethods: define_attribute_methods で先にメソッド生成し、
#   method_missing はマッチ時の委譲に限定する構成を採用している
#
# すぐ使える if-then ルール:
# - if メソッド名を配列で列挙できる then define_method / attr_reader / attr_accessor で事前定義する
# - if 未知メソッドを受ける必要がある then `prefix` など明確なパターンのみ method_missing で受ける
# - if method_missing を実装する then respond_to_missing? を必ず実装し、最後に super を呼ぶ

result("best_practice_if_1", "if 列挙可能 then 事前定義（define_method/attr_*）")
result("best_practice_if_2", "if 動的受理が必要 then method_missing は限定パターンのみ")
result("best_practice_if_3", "if method_missing を使う then respond_to_missing? + super をセット")

# define_singleton_method で「1オブジェクト限定拡張」を確認するセクション。

# ------------------------------------------------------------
# 4) define_singleton_method（単一オブジェクトだけ拡張）
# ------------------------------------------------------------
section("define_singleton_method（単一オブジェクトだけ拡張）")
# 用語解説:
# - **define_singleton_method**: 特定のオブジェクト1つだけにメソッドを追加するメソッド
#
# なぜこれを学ぶのか:
# define_method はクラス全体にメソッドを追加しますが、
# define_singleton_method は特定のオブジェクト1つだけにメソッドを追加します。
# これにより、他のオブジェクトに影響を与えずに、1つだけカスタマイズできます。
#
# 何を確認するか:
# - `obj.ping` は呼べること
# - `ping` の owner は `obj.singleton_class` であること
#
# どう確認するか:
# 呼び出し結果と owner 比較の真偽値を `result` で並べて確認する。

obj = Object.new

# obj という1つのオブジェクトだけに ping メソッドを追加
obj.define_singleton_method(:ping) { "pong" }

# 追加したメソッドを呼び出す
result("obj.ping", obj.ping)
result("obj.public_send(:ping)", obj.public_send(:ping))

# ping メソッドの owner が obj の特異クラスであることを確認
result("obj.method(:ping).owner == obj.singleton_class", obj.method(:ping).owner == obj.singleton_class)

# 3問で method_missing 実装上の必須条件を説明できるか確認するセクション。

# ------------------------------------------------------------
# 5) 理解チェック (3問)
# ------------------------------------------------------------
section("理解チェック (3問)")
# 用語解説:
# - **理解チェック**: 仕様説明を、実装上の失敗パターン込みで再現できるか確認する手順
#
# なぜこれを学ぶのか:
# method_missing は便利だが、`super` や `respond_to_missing?` を外すと障害化しやすい。
#
# 何を確認するか:
# - introspection 整合性
# - 未知メソッド時の `super` 必要性
# - define_method と define_singleton_method の作用範囲
#
# どう確認するか:
# 3問とも、答えを `irb` で再現してから解答例と照合する。

puts "Q1. `method_missing` 実装時に `respond_to_missing?` を揃える理由を答えよ。"
puts "Q2. `super` を呼ばない `method_missing` の問題を1つ答えよ。"
puts "Q3. `define_method` と `define_singleton_method` の対象範囲の違いを答えよ。"
puts ""
puts "【解答例】"
puts "A1. `respond_to?` / `method` 取得などの introspection と実際の呼び出し挙動を一致させるため。"
puts "A2. 未知メソッドを握りつぶして `NoMethodError` が出ず、誤検知やデバッグ困難を招く。"
puts "A3. `define_method` はクラス（全インスタンス）へ定義、`define_singleton_method` は1オブジェクトだけに定義。"

puts "\n完了: 動的メソッドと introspection の整合を確認しました。"
puts "次のステップ: オープンクラスとRefinements（04_open_class_monkey_patch_refinements.rb）に進んでください。"
