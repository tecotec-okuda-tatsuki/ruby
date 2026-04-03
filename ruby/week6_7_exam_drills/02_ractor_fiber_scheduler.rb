# frozen_string_literal: true

# このファイルで学ぶこと:
# - Ractor の shareable 制約と Fiber Scheduler の前提を確認する。
# なぜ学ぶか:
# - Ruby 3 の並行モデルは制約が明確で、前提を外すと即エラーになるため。
# このファイルを終えるとできること:
# - shareable オブジェクトを判定し、Ractor 利用時のデータ設計を決められる。

require_relative "../common/output_helper"
extend LearnOutputHelper

section("Week6-7 / Ractor, Fiber Scheduler")

section("公式リンク")
# 並行実行の制約（shareable）と scheduler 前提を公式で確認する。
# 迷ったときは、必ずここに戻って正確な定義を確認してください。
doc("https://docs.ruby-lang.org/en/3.3/Ractor.html")
doc("https://docs.ruby-lang.org/en/3.3/Fiber/Scheduler.html")

section("Ractor.shareable?")
# なぜ:
# Ractor はデータ競合を避けるため、共有可能オブジェクトを厳密に制限する。
# 「安全性優先で制約を強くする」という Ruby 3 並行モデルの思想がここにある。
#
# 何を確認する:
# freeze 済み immutable は shareable、mutable は非 shareable になること。
# freeze されたオブジェクトと、未 freeze のオブジェクトを比較する。
immutable = { name: "taro".freeze }.freeze
mutable = { name: "taro" }

result("Ractor.shareable?(immutable)", Ractor.shareable?(immutable))
result("Ractor.shareable?(mutable)", Ractor.shareable?(mutable))
expected("Ractor.shareable?(immutable)", "true")
expected("Ractor.shareable?(mutable)", "false")

section("Ractor のメッセージ受け渡し")
# なぜ:
# 共有メモリではなく message passing に寄せることで、
# スレッド間のロック競合ではなくデータ受け渡しを明示化する設計。
#
# 何を確認する:
# send/receive/take の流れで値が受け渡されること。
# Ractor.receive で受け取り、take で結果を取り出す。
worker = Ractor.new do
  value = Ractor.receive
  value * 2
end

worker.send(21)
result("worker.take", worker.take)
expected("worker.take", "42")

section("Fiber scheduler の前提")
# なぜ:
# Fiber.schedule は「非同期 I/O を scheduler が差し替える」前提機能。
# scheduler 不在時は意味を持たないため、RuntimeError で早期失敗する。
#
# 何を確認する:
# scheduler が nil の状態で Fiber.schedule が失敗すること。
# scheduler 未設定だと Fiber.schedule は RuntimeError になる。
result("Fiber.scheduler.nil?", Fiber.scheduler.nil?)

begin
  Fiber.schedule { 1 + 1 }
rescue RuntimeError => e
  result("Fiber.schedule without scheduler", e.class)
  note(e.message)
  note("成功させるには `Fiber.set_scheduler(...)` で scheduler 実装を先に設定する")
end

section("理解チェック (3問)")
# このセクションでは、この章の理解度を確認します。
# 答えを見る前に、まず自分で考えてみてください。
# 3問とも「どの API を呼ぶか」を具体名で答える。

puts "Q1. `Ractor.shareable?` が false になる代表例を1つ挙げよ。"
puts "Q2. Ractor 間で値を渡すメソッド名を2つ答えよ。"
puts "Q3. `Fiber.schedule` 実行前に何を設定する必要があるか答えよ。"
puts ""
puts "【解答例】"
puts "A1. 未 freeze の mutable オブジェクト（例: `{} / []`）は通常 `false`。"
puts "A2. `send` と `receive`（結果取得側では `take` も使う）。"
puts "A3. `Fiber.set_scheduler(...)` で scheduler 実装を先に設定する。"

puts "\n完了: Ractor と Fiber scheduler の前提仕様を確認しました。"
puts "次のステップ: Week8-12 Rails内部構造に進んでください。"
