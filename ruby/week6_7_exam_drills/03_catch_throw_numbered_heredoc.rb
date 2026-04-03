# frozen_string_literal: true

# このファイルで学ぶこと:
# - catch/throw、ナンバードパラメータ、heredoc 記法を確認する。
# なぜ学ぶか:
# - 試験で頻出の文法を実行ベースで押さえると、暗記でなく判定できるようになるため。
# このファイルを終えるとできること:
# - 多重ループ脱出、短いブロック記法、複数行文字列定義を正しく書ける。

require_relative "../common/output_helper"
extend LearnOutputHelper

section("Week6-7 / catch, throw, numbered parameters, heredoc")

section("公式リンク")
# 大域脱出は Kernel#catch / #throw が一次情報。
# ナンバードパラメータとヒアドキュメントは syntax の文法仕様を確認する。
# 迷ったときは、必ずここに戻って正確な定義を確認してください。
doc("https://docs.ruby-lang.org/en/3.3/Kernel.html")
doc("https://docs.ruby-lang.org/en/3.3/syntax/calling_methods_rdoc.html")
doc("https://docs.ruby-lang.org/en/3.3/syntax/literals_rdoc.html")

section("catch / throw（大域脱出）")
# なぜ:
# 多重ループの深い位置で探索終了したい場合、break だけでは外側まで抜けられない。
# catch/throw を使うと、指定タグまで一気に脱出できる。
#
# 何を確認する:
# throw した値が catch の戻り値になること。
def find_position(matrix, target)
  catch(:found) do
    matrix.each_with_index do |row, i|
      row.each_with_index do |n, j|
        throw :found, [i, j] if n == target
      end
    end
    nil
  end
end

table = [[10, 20], [30, 42], [50, 60]]
result("find_position(table, 42)", find_position(table, 42).inspect)
result("find_position(table, 99)", find_position(table, 99).inspect)
expected("find_position(table, 42)", "[1, 1]")
expected("find_position(table, 99)", "nil")

section("ナンバードパラメータ（_1, _2）")
# なぜ:
# 1行変換でブロック引数名を書くコストを減らせる。
#
# 何を確認する:
# 配列ブロックでは _1、Hash ブロックでは _1/_2 が使えること。
doubled = [1, 2, 3].map { _1 * 2 }
labels = { name: "Taro", city: "Tokyo" }.map { "#{_1}=#{_2}" }

result("doubled", doubled.inspect)
result("labels", labels.inspect)
expected("doubled", "[2, 4, 6]")

section("ヒアドキュメント（<<~）")
# なぜ:
# 複数行文字列（SQL/JSON/メール本文）を読みやすく保持できる。
#
# 何を確認する:
# <<~ を使うとインデントを揃えて書いても先頭余白を除去できること。
sql = <<~SQL
  SELECT id, name
  FROM users
  WHERE active = 1
SQL

result("sql.lines.size", sql.lines.size)
result("sql.lines.first.chomp", sql.lines.first.chomp)
result("sql.include?('FROM users')", sql.include?("FROM users"))
expected("sql.lines.size", "3")

section("理解チェック (3問)")
# このセクションでは、この章の理解度を確認します。
# 答えを見る前に、まず自分で考えてみてください。
# 1問目は「catch の戻り値」を明確に答える。

puts "Q1. `throw :found, 123` が実行されたとき、対応する catch の戻り値は何か。"
puts "Q2. `{a: 1}.map { ... }` でキーと値をナンバードパラメータで受ける書き方を示せ。"
puts "Q3. `<<` と `<<~` の違いを1行で答えよ。"
puts ""
puts "【解答例】"
puts "A1. `123`（throw の第2引数）が catch の戻り値になる。"
puts 'A2. `{a: 1}.map { "#{_1}=#{_2}" }`'
puts "A3. `<<~` は共通インデントを除去する。`<<` は除去しない。"

puts "\n完了: catch/throw、ナンバードパラメータ、ヒアドキュメントを確認しました。"
puts "次のステップ: eval と instance_variable_get（04_eval_and_instance_variable_get.rb）に進んでください。"
