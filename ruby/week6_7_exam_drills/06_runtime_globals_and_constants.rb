# frozen_string_literal: true

# このファイルで学ぶこと:
# - 組み込み定数・擬似変数・グローバル変数の参照方法を確認する。
# なぜ学ぶか:
# - 実行環境依存の不具合を切り分けるには、ランタイム情報の取得方法が必要なため。
# このファイルを終えるとできること:
# - RUBY_VERSION や __FILE__ などを使って環境情報をコード内で取得できる。

require_relative "../common/output_helper"
extend LearnOutputHelper

section("Week6-7 / Runtime Globals and Constants")

section("公式リンク")
# 実行環境まわりの組み込み情報は globals と syntax(misc) が一次情報。
# 迷ったときは、必ずここに戻って正確な定義を確認してください。
doc("https://docs.ruby-lang.org/en/3.3/globals_rdoc.html")
doc("https://docs.ruby-lang.org/en/3.3/syntax/miscellaneous_rdoc.html")

section("組み込み定数: RUBY_VERSION / RUBY_PLATFORM")
# なぜ:
# 実行環境差分を把握して、互換性問題の切り分けを速くする。
#
# 何を確認する:
# 現在の Ruby バージョンとプラットフォームを取得できること。
result("RUBY_VERSION", RUBY_VERSION)
result("RUBY_PLATFORM", RUBY_PLATFORM)
result("RUBY_ENGINE", RUBY_ENGINE)

section("組み込み擬似変数: __FILE__ / __LINE__")
# なぜ:
# ログ出力やエラー位置の追跡で現在ファイル/行番号を使う。
#
# 何を確認する:
# __FILE__ は実行中ファイル、__LINE__ は現在行番号を返すこと。
file_value = __FILE__
line_value = __LINE__ + 1
result("__FILE__", file_value)
result("__LINE__ sample", line_value)
result("File.basename(__FILE__)", File.basename(__FILE__))
expected("File.basename(__FILE__)", "06_runtime_globals_and_constants.rb")

section("グローバル変数: $LOAD_PATH / $LOADED_FEATURES")
# なぜ:
# require が失敗したとき、探索パスと読み込み済み一覧を見れば原因特定できる。
#
# 何を確認する:
# $LOAD_PATH が配列、$LOADED_FEATURES が配列で要素数を持つこと。
result("$LOAD_PATH.class", $LOAD_PATH.class)
result("$LOAD_PATH.any? { _1.include?('ruby') }", $LOAD_PATH.any? { _1.include?("ruby") })
result("$LOADED_FEATURES.class", $LOADED_FEATURES.class)
result("$LOADED_FEATURES.size > 0", $LOADED_FEATURES.size > 0)
expected("$LOAD_PATH.class", "Array")
expected("$LOADED_FEATURES.class", "Array")

section("ARGV")
# なぜ:
# CLI ツール作成時は引数受け取りが必須になる。
#
# 何を確認する:
# 実行時引数が ARGV 配列に入ること。
result("ARGV.class", ARGV.class)
result("ARGV", ARGV.inspect)
note("例: `rbenv exec ruby ruby/week6_7_exam_drills/06_runtime_globals_and_constants.rb one two`")
note("上記実行時は ARGV が [\"one\", \"two\"] になる。")

section("理解チェック (3問)")
# このセクションでは、この章の理解度を確認します。
# 答えを見る前に、まず自分で考えてみてください。

puts "Q1. `require` 失敗時に最初に確認するグローバル変数を2つ答えよ。"
puts "Q2. `__FILE__` と `__LINE__` が返す値を答えよ。"
puts "Q3. `ARGV` に `a b` を渡したときの中身を答えよ。"
puts ""
puts "【解答例】"
puts "A1. `$LOAD_PATH` と `$LOADED_FEATURES`。"
puts "A2. 実行中ファイルパスと現在行番号。"
puts "A3. `[\"a\", \"b\"]`"

puts "\n完了: 実行環境の組み込み変数/定数を確認しました。"
puts "次のステップ: 受験前は Ruby 3.1.x で全ドリルを再実行してください。"
