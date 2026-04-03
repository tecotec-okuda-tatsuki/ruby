# frozen_string_literal: true

# このファイルで学ぶこと:
# - Thread/Mutex/Queue を使った並行処理の基本パターンを確認する。
# なぜ学ぶか:
# - 共有データを無防備に更新すると競合が起き、再現しづらい不具合になるため。
# このファイルを終えるとできること:
# - Mutex と Queue を使って、競合を避けたワーカ処理を実装できる。

require "thread"
require_relative "../common/output_helper"
extend LearnOutputHelper

# ------------------------------------------------------------
# 0) Week4 / Thread, Mutex, Queue
# ------------------------------------------------------------
section("Week4 / Thread, Mutex, Queue")


# ------------------------------------------------------------
# 1) 公式リンク
# ------------------------------------------------------------
section("公式リンク")
# 迷ったときは、必ずここに戻って正確な定義を確認してください。
# Thread、Mutex、Queue は並行処理の基本です。
doc("https://docs.ruby-lang.org/en/3.3/Thread.html")
doc("https://docs.ruby-lang.org/en/3.3/Thread/Mutex.html")
doc("https://docs.ruby-lang.org/en/3.3/Thread/Queue.html")

# ------------------------------------------------------------
# 2) Thread の基本
# ------------------------------------------------------------
section("Thread の基本")
values = []
threads = 3.times.map do |i|
  Thread.new do
    sleep(0.01 * i)
    values << "t#{i}"
  end
end
threads.each(&:join)
result("values.size", values.size)
expected("values.size", "3")

# ------------------------------------------------------------
# 3) Mutex による排他制御
# ------------------------------------------------------------
section("Mutex による排他制御")
mutex = Mutex.new
counter = 0
workers = 10.times.map do
  Thread.new do
    100.times do
      mutex.synchronize { counter += 1 }
    end
  end
end
workers.each(&:join)
result("counter", counter)
expected("counter", "1000")

# ------------------------------------------------------------
# 4) Queue によるスレッド間通信
# ------------------------------------------------------------
section("Queue によるスレッド間通信")
queue = Queue.new
producer = Thread.new do
  %w[a b c].each { |item| queue << item }
  queue << :done
end

consumer_values = []
consumer = Thread.new do
  loop do
    item = queue.pop
    break if item == :done
    consumer_values << item.upcase
  end
end

[producer, consumer].each(&:join)
result("consumer_values", consumer_values.inspect)
expected("consumer_values", "[\"A\", \"B\", \"C\"]")

# ------------------------------------------------------------
# 5) 理解チェック (3問)
# ------------------------------------------------------------
section("理解チェック (3問)")
# このセクションでは、この章の理解度を確認します。
# 答えを見る前に、まず自分で考えてみてください。

puts "Q1. `Thread#join` を呼ばないと何が起きうるか。"
puts "Q2. `Mutex#synchronize` の役割を答えよ。"
puts "Q3. `Queue#pop` はキューが空のときどう振る舞うか。"
puts ""
puts "【解答例】"
puts "A1. メインスレッドが先に終了して、子スレッドの処理完了を待てない場合がある。"
puts "A2. 共有資源への同時アクセスを防ぎ、競合を避ける。"
puts "A3. 要素が入るまで待機する（ブロッキング）。"

puts "\n完了: Thread / Mutex / Queue の基礎を確認しました。"
puts "次のステップ: 文字エンコーディング（02_encoding_and_string.rb）に進んでください。"
