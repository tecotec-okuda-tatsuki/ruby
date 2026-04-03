# frozen_string_literal: true

# このファイルで学ぶこと:
# - デフォルト引数・キーワード引数・可変長引数の受け渡し規則を確認する。
# なぜ学ぶか:
# - 引数境界を曖昧にすると呼び出し側の互換性が崩れ、保守コストが上がるため。
# このファイルを終えるとできること:
# - 将来拡張しやすいメソッドシグネチャを設計し、引数エラーを防げる。

require_relative "../common/output_helper"
extend LearnOutputHelper

# このファイル全体のテーマ: 引数仕様（デフォルト/キーワード/展開）の境界条件を確認する。

# ------------------------------------------------------------
# 0) Week3-5 / Default, Keyword, Splat Arguments
# ------------------------------------------------------------
section("Week3-5 / Default, Keyword, Splat Arguments")

# ------------------------------------------------------------
# 1) 公式リンク
# ------------------------------------------------------------
# 一次情報の参照先を固定し、引数受け渡し規則で迷ったときに戻るセクション。
section("公式リンク")
# 引数の受け渡し規則は methods / calling_methods で確認する。
# 迷ったときは、必ずここに戻って正確な定義を確認してください。
doc("https://docs.ruby-lang.org/en/3.3/syntax/methods_rdoc.html")
doc("https://docs.ruby-lang.org/en/3.3/syntax/calling_methods_rdoc.html")

# デフォルト引数が「省略時のみ適用」されることを確認するセクション。

# ------------------------------------------------------------
# 2) デフォルト引数
# ------------------------------------------------------------
section("デフォルト引数")
# 用語解説:
# - **デフォルト引数（optional argument）**: 呼び出し側が省略したときに使われる既定値
#
# なぜこれを学ぶのか:
# 呼び出し側の負担を減らしつつ、関数の標準挙動を明示できる。
# Ruby は optional 引数を宣言で表現できるため、分岐コードを減らせる。
#
# 何を確認するか:
# 引数省略時だけ既定値が使われ、明示指定時は上書きされること。
#
# どう確認するか:
# `greet()` と `greet("Taro")` を並べて実行し、戻り値の差を比較する。
# 引数省略時は "Guest" が使われる。
def greet(name = "Guest")
  "Hello, #{name}"
end

result("greet()", greet)
result('greet("Taro")', greet("Taro"))
expected("greet()", "Hello, Guest")

# キーワード引数で「必須キー」と「任意キー」を分離できることを確認するセクション。

# ------------------------------------------------------------
# 3) キーワード引数
# ------------------------------------------------------------
section("キーワード引数")
# 用語解説:
# - **キーワード引数**: 引数名を明示して渡す形式（`name: "Taro"`）
#
# なぜこれを学ぶのか:
# 位置引数だけだと意味が伝わりにくく、引数順ミスも起こりやすい。
# キーワード引数は「意味を名前で固定」して読みやすさと安全性を上げる。
#
# 何を確認するか:
# 必須キー（name, age）と任意キー（admin）の区別。
#
# どう確認するか:
# `admin` 省略ケースと明示ケースを両方実行し、返却 Hash を比較する。
# name: と age: は必須、admin: は省略可能。
def build_user(name:, age:, admin: false)
  { name: name, age: age, admin: admin }
end

result('build_user(name: "Hanako", age: 20)', build_user(name: "Hanako", age: 20).inspect)
result('build_user(name: "Jiro", age: 30, admin: true)', build_user(name: "Jiro", age: 30, admin: true).inspect)

# 可変長受け取り（*args/**kwargs）の型と実体を確認するセクション。

# ------------------------------------------------------------
# 4) *args / **kwargs
# ------------------------------------------------------------
section("*args / **kwargs")
# 用語解説:
# - `*args`: 余剰の位置引数を配列で受け取る
# - `**kwargs`: 余剰のキーワード引数を Hash で受け取る
#
# なぜこれを学ぶのか:
# API 設計時に可変引数を許可する場合、受け取り形式を間違えると呼び出し互換性が崩れる。
#
# 何を確認するか:
# - `sum_all` が任意個数の数値を合計できること
# - `profile_line` が任意キーを文字列化できること
#
# どう確認するか:
# 位置引数4個とキーワード2個の2パターンを実行して、配列/Hash受け取り結果を確認する。
# *args は位置引数、**kwargs はキーワード引数を配列/Hashで受ける。
def sum_all(*numbers)
  numbers.reduce(0, :+)
end

def profile_line(**attrs)
  attrs.map { |k, v| "#{k}=#{v}" }.join(", ")
end

result("sum_all(1,2,3,4)", sum_all(1, 2, 3, 4))
result('profile_line(name: "Taro", city: "Tokyo")', profile_line(name: "Taro", city: "Tokyo"))

# Ruby 3 で位置引数 Hash とキーワード引数が自動変換されないことを確認するセクション。

# ------------------------------------------------------------
# 5) Ruby 3 の keyword 分離
# ------------------------------------------------------------
section("Ruby 3 の keyword 分離")
# 用語解説:
# - **keyword 分離**: 位置引数とキーワード引数を別系統として扱う Ruby 3 の仕様
#
# なぜこれを学ぶのか:
# Ruby 2 系の「最後の Hash を暗黙 keyword 変換」は曖昧さを生んだため、
# Ruby 3 では位置引数とキーワード引数を厳密分離してバグを減らした。
#
# 何を確認するか:
# Hash をそのまま渡すと失敗し、`**` 展開でのみ成功すること。
#
# どう確認するか:
# 同じ `hash_arg` で `keyword_only(hash_arg)` と `keyword_only(**hash_arg)` を実行し、
# 前者が ArgumentError、後者が成功になることを比較する。
# Ruby 3 では、最後の Hash は自動で keyword に変換されない。
def keyword_only(name:)
  "name=#{name}"
end

hash_arg = { name: "Mika" }
begin
  keyword_only(hash_arg)
rescue ArgumentError => e
  result("keyword_only(hash_arg)", e.class)
end
result("keyword_only(**hash_arg)", keyword_only(**hash_arg))
expected("keyword_only(hash_arg)", "ArgumentError")

# 3問で引数受け渡し規則を再現説明できるか確認するセクション。

# ------------------------------------------------------------
# 6) 理解チェック (3問)
# ------------------------------------------------------------
section("理解チェック (3問)")
# 用語解説:
# - **理解チェック**: 仕様差を、失敗ケース込みで説明できるか確認する手順
#
# なぜこれを学ぶのか:
# 引数仕様はエラー条件まで把握しないと実務コードの呼び出し失敗を防げない。
#
# 何を確認するか:
# - `*args` / `**kwargs` の受け取り対象
# - Ruby 3 keyword 分離の失敗条件
# - splat 展開時の実際の返り値
#
# どう確認するか:
# 3問を先に回答し、`irb` で実行して解答例と一致するか照合する。

puts "Q1. `*args` と `**kwargs` の受け取り対象を答えよ。"
puts "Q2. Ruby 3 で `keyword_only(hash_arg)` が失敗する理由を答えよ。"
puts "Q3. `sum_all(*[10,20,30])` の返り値を答えよ。"
puts ""
puts "【解答例】"
puts "A1. `*args` は位置引数を配列で受け、`**kwargs` はキーワード引数をHashで受ける。"
puts "A2. Ruby 3 は位置引数のHashをキーワード引数へ暗黙変換しないため（`**` 展開が必要）。"
puts "A3. `60`"

puts "\n完了: 引数仕様と展開ルールを確認しました。"
puts "次のステップ: VM・GC・ObjectSpace（06_vm_gc_objectspace.rb）に進んでください。"
