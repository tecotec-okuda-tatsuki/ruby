# frozen_string_literal: true

# このファイルで学ぶこと:
# - require/load の挙動差と object_id/equal? の同一性判定を確認する。
# なぜ学ぶか:
# - 読み込み重複と参照比較の誤りは、初学者が試験と実務でつまずきやすい論点のため。
# このファイルを終えるとできること:
# - ファイル読み込みの再実行有無を説明し、同値と同一の違いを判定できる。

require "tmpdir"
require_relative "../common/output_helper"
extend LearnOutputHelper

section("Week6-7 / require, load, object_id")

section("公式リンク")
# require/load の正確な挙動は Kernel ドキュメントを基準に確認する。
# 迷ったときは、必ずここに戻って正確な定義を確認してください。
doc("https://docs.ruby-lang.org/en/3.3/Kernel.html")
doc("https://docs.ruby-lang.org/en/3.3/Object.html")

section("object_id と equal?")
# なぜ:
# 参照比較と値比較を誤ると、キャッシュ判定や差分検出で不具合になりやすい。
# Ruby が `==` と `equal?` を分ける理由を先に押さえる。
#
# 何を確認する:
# 同値（==）でも同一（equal?）ではないケースがあること。
# 同じ文字列内容でも、別インスタンスなら object_id は異なる。
a = "ruby"
b = String.new("ruby")
c = a

result("a.object_id", a.object_id)
result("b.object_id", b.object_id)
result("c.object_id", c.object_id)
result("a == b", a == b)
result("a.equal?(b)", a.equal?(b))
result("a.equal?(c)", a.equal?(c))
expected("a == b", "true")
expected("a.equal?(b)", "false")

section("require と load の実測")
# なぜ:
# Ruby のコード読み込みは「一度だけ読みたい」場面と
# 「毎回再評価したい」場面があり、API が分かれている。
# 設計意図を理解して使い分けるのが重要。
#
# 何を確認する:
# load は毎回実行、require は初回のみ実行で2回目は false になること。
# 一時ディレクトリにテスト用ファイルを作り、再読込挙動を可視化する。
Dir.mktmpdir("load_require_demo") do |dir|
  feature = File.join(dir, "demo_feature.rb")
  File.write(feature, <<~CODE)
    $demo_counter ||= 0
    $demo_counter += 1
    puts "demo_feature loaded: #{$demo_counter}"
  CODE

  note("`$demo_counter` はグローバル変数（学習用）で、再読み込み回数の観測に使っている")
  $demo_counter = 0
  # load は毎回ファイルを評価する。
  load feature
  load feature
  result("$demo_counter after load x2", $demo_counter)
  expected("$demo_counter after load x2", "2")

  $demo_counter = 0
  # require は最初だけ評価し、2回目以降は false を返す。
  first = require feature
  second = require feature
  result("require first", first)
  result("require second", second)
  result("$demo_counter after require x2", $demo_counter)
  result("$LOADED_FEATURES include feature", $LOADED_FEATURES.include?(feature))
  expected("require second", "false")
  expected("$demo_counter after require x2", "1")
end

section("require_relative")
# なぜ:
# 学習プロジェクトのようなローカル構成では、
# 実行場所に依存しにくい相対読み込みが再現性を高める。
#
# 何を確認する:
# helper の絶対パスと `$LOADED_FEATURES` を突き合わせて読み込み済みを確認する。
# 学習プロジェクト内の相対パス読み込みは require_relative が基本。
helper_path = File.expand_path("../common/output_helper.rb", __dir__)
result("helper_path", helper_path)
result("$LOADED_FEATURES include helper", $LOADED_FEATURES.any? { |f| f.end_with?("/common/output_helper.rb") })

section("理解チェック (3問)")
# このセクションでは、この章の理解度を確認します。
# 答えを見る前に、まず自分で考えてみてください。
# 2問目は「戻り値 true/false」を明確に答える。

puts "Q1. `load` と `require` の再実行挙動の違いを答えよ。"
puts "Q2. `require` の2回目の戻り値を答えよ。"
puts "Q3. `equal?` と `==` の差を1行コードで示せ。"
puts ""
puts "【解答例】"
puts "A1. `load` は毎回ファイルを再評価、`require` は初回のみ読み込み（2回目以降は再評価しない）。"
puts "A2. `false`"
puts "A3. 例: `a='x'; b=String.new('x'); [a==b, a.equal?(b)] #=> [true, false]`"

puts "\n完了: require/load と object_id の差を実測しました。"
puts "次のステップ: Ractor・Fiber・Scheduler（02_ractor_fiber_scheduler.rb）に進んでください。"
