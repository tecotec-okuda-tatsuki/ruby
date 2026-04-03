# frozen_string_literal: true

# このファイルで学ぶこと:
# - Time/Date/Singleton/Forwardable の基本 API を確認する。
# なぜ学ぶか:
# - 標準ライブラリで解決できる処理を自作すると保守負担が増えるため。
# このファイルを終えるとできること:
# - 時刻計算、単一インスタンス化、委譲メソッド定義を標準 API で実装できる。

require "time"
require "date"
require "singleton"
require "forwardable"
require_relative "../common/output_helper"
extend LearnOutputHelper

section("Week6-7 / time, date, singleton, forwardable")

section("公式リンク")
# 試験範囲に出る標準添付ライブラリをここで固定する。
# 迷ったときは、必ずここに戻って正確な定義を確認してください。
doc("https://docs.ruby-lang.org/en/3.3/Time.html")
doc("https://docs.ruby-lang.org/en/3.3/Date.html")
doc("https://docs.ruby-lang.org/en/3.3/Singleton.html")
doc("https://docs.ruby-lang.org/en/3.3/Forwardable.html")

section("Time")
# なぜ:
# ログ・ジョブ・期限処理で時刻計算が必須になる。
#
# 何を確認する:
# parse した時刻の型、UTC変換、差分秒が取れること。
t1 = Time.parse("2026-04-01 09:00:00 +0900")
t2 = Time.parse("2026-04-01 09:01:30 +0900")

result("t1.class", t1.class)
result("t1.utc.strftime('%Y-%m-%d %H:%M')", t1.utc.strftime("%Y-%m-%d %H:%M"))
result("(t2 - t1).to_i", (t2 - t1).to_i)
expected("(t2 - t1).to_i", "90")

section("Date")
# なぜ:
# 日付単位の締め処理では Date の加減算が使われる。
#
# 何を確認する:
# Date の翌日/前日計算ができること。
day = Date.new(2026, 4, 2)
result("day.to_s", day.to_s)
result("day.next_day.to_s", day.next_day.to_s)
result("day.prev_day.to_s", day.prev_day.to_s)
expected("day.next_day.to_s", "2026-04-03")

section("Singleton")
# なぜ:
# アプリ全体で1インスタンスに固定したい設定オブジェクトで使う。
#
# 何を確認する:
# instance が同一オブジェクトを返し、new が直接呼べないこと。
class AppConfig
  include Singleton
  attr_accessor :mode
end

config1 = AppConfig.instance
config2 = AppConfig.instance
config1.mode = "production"

result("config1.equal?(config2)", config1.equal?(config2))
result("config2.mode", config2.mode)
begin
  AppConfig.new
rescue NoMethodError => e
  result("AppConfig.new", e.class)
end
expected("config1.equal?(config2)", "true")

section("Forwardable")
# なぜ:
# 内部配列や内部オブジェクトへの委譲メソッドを簡潔に定義できる。
#
# 何を確認する:
# def_delegators で内部配列へ << / size / first を委譲できること。
class TaskList
  extend Forwardable

  def initialize
    @items = []
  end

  def_delegators :@items, :<<, :size, :first
end

tasks = TaskList.new
tasks << "write"
tasks << "read"

result("tasks.size", tasks.size)
result("tasks.first", tasks.first)
expected("tasks.size", "2")

section("理解チェック (3問)")
# このセクションでは、この章の理解度を確認します。
# 答えを見る前に、まず自分で考えてみてください。

puts "Q1. `Time.parse` で作った2時刻の差分秒を求める式を1行で書け。"
puts "Q2. `Singleton` を include したクラスで `new` が失敗する理由を答えよ。"
puts "Q3. `Forwardable` で `@items` に `size` を委譲する1行を書け。"
puts ""
puts "【解答例】"
puts "A1. `t2 - t1`（秒数の Float が返る）。"
puts "A2. `new` が private 化され、`instance` 経由だけに制限されるため。"
puts "A3. `def_delegators :@items, :size`"

puts "\n完了: time/date/singleton/forwardable の基本を確認しました。"
puts "次のステップ: 実行環境の組み込み変数/定数（06_runtime_globals_and_constants.rb）に進んでください。"
