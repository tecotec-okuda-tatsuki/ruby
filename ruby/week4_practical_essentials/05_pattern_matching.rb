# frozen_string_literal: true

# このファイルで学ぶこと:
# - case/in のパターンマッチで構造化データを分解する手順を確認する。
# なぜ学ぶか:
# - ネストした hash/array の分岐を if 連打で書くと可読性が急落するため。
# このファイルを終えるとできること:
# - 入力構造に応じた分岐を pattern matching で簡潔に書ける。

require_relative "../common/output_helper"
extend LearnOutputHelper

# ------------------------------------------------------------
# 0) Week4 / Pattern Matching
# ------------------------------------------------------------
section("Week4 / Pattern Matching")


# ------------------------------------------------------------
# 1) 公式リンク
# ------------------------------------------------------------
section("公式リンク")
# 迷ったときは、必ずここに戻って正確な定義を確認してください。
# パターンマッチングは、Ruby 2.7以降の新機能で、構造化データの分解に便利です。
doc("https://docs.ruby-lang.org/en/3.3/syntax/pattern_matching_rdoc.html")

# ------------------------------------------------------------
# 2) case/in の基本
# ------------------------------------------------------------
section("case/in の基本")
payload = { type: "user", data: { name: "Taro", age: 20 } }

message =
  case payload
  in { type: "user", data: { name:, age: age } }
    "#{name}(#{age})"
  else
    "unknown"
  end

result("message", message)
expected("message", "Taro(20)")

# ------------------------------------------------------------
# 3) 配列パターン
# ------------------------------------------------------------
section("配列パターン")
arr = [1, 2, 3]
kind =
  case arr
  in [first, second, *rest]
    "first=#{first}, second=#{second}, rest=#{rest.inspect}"
  else
    "no match"
  end
result("kind", kind)

# ------------------------------------------------------------
# 4) Hash パターン
# ------------------------------------------------------------
section("Hash パターン")
event = { action: "create", target: "post", id: 10 }
status =
  case event
  in { action: "create", target: "post", id: Integer => id }
    "created:#{id}"
  else
    "skip"
  end
result("status", status)
expected("status", "created:10")

# ------------------------------------------------------------
# 5) 理解チェック (3問)
# ------------------------------------------------------------
section("理解チェック (3問)")
# このセクションでは、この章の理解度を確認します。
# 答えを見る前に、まず自分で考えてみてください。

puts "Q1. `case/when` と `case/in` の用途の違いを答えよ。"
puts "Q2. `in [a, b, *rest]` の `*rest` は何を表すか。"
puts "Q3. `Integer => id` の意味を答えよ。"
puts ""
puts "【解答例】"
puts "A1. `when` は条件比較中心、`in` はデータ構造の分解と束縛中心。"
puts "A2. 残り要素を配列として受け取る。"
puts "A3. Integer にマッチした値を `id` へ束縛する。"

puts "\n完了: パターンマッチングの基礎を確認しました。"
puts "次のステップ: Week6-7 試験対策（load/require、Ractor/Fiber）に進んでください。"
