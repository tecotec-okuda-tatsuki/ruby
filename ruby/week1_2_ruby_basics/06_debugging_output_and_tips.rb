# frozen_string_literal: true

# このファイルで学ぶこと:
# - inspect/p/pp/binding.irb を使ったデバッグ出力の使い分けを確認する。
# なぜ学ぶか:
# - 値の観測方法がないと原因調査が遅くなり、修正の正確性が下がるため。
# このファイルを終えるとできること:
# - 実行中の状態を最小コストで可視化し、再現手順に沿って不具合を絞り込める。

require "pp"
require_relative "../common/output_helper"
extend LearnOutputHelper

# ------------------------------------------------------------
# 0) Week1-2 / Debug Output and Tips
# ------------------------------------------------------------
section("Week1-2 / Debug Output and Tips")

# ------------------------------------------------------------
# 1) 公式リンク
# ------------------------------------------------------------
section("公式リンク")
# 迷ったらまず一次情報に戻る。`inspect`/`p`/`pp` の定義を確認する。
# 迷ったときは、必ずここに戻って正確な定義を確認してください。
# 特に binding.irb は、デバッグで非常に強力なツールです。
doc("https://docs.ruby-lang.org/en/3.3/Object.html#method-i-inspect")
doc("https://docs.ruby-lang.org/en/3.3/Kernel.html#method-i-p")
doc("https://docs.ruby-lang.org/en/3.3/Kernel.html#method-i-puts")
doc("https://docs.ruby-lang.org/en/3.3/pp/PP.html")
doc("https://docs.ruby-lang.org/en/3.3/Binding.html#method-i-irb")

# ------------------------------------------------------------
# 2) inspect / p / puts / pp の使い分け
# ------------------------------------------------------------
section("inspect / p / puts / pp の使い分け")
# 用語解説:
# - **デバッグ**: プログラムのバグ（不具合）を見つけて修正する作業
# - **inspect**: オブジェクトの内部構造を開発者向けに文字列化するメソッド
# - **p**: inspect を使って値を表示し、その値を返すメソッド
# - **puts**: 人間が読みやすい形式で値を表示するメソッド
# - **pp**: pretty print（きれいに印刷）の略。ネスト構造を見やすく整形
#
# なぜこれを学ぶのか:
# デバッグでは「データの中身を正確に見る」ことが最も重要です。
# しかし、表示方法によって見え方が変わるため、適切なメソッドを選ばないと
# データを誤解してしまう可能性があります。
#
# 各メソッドの役割:
# - **inspect**: 開発者向けの正確な表現（データ構造がわかる）
# - **puts**: 人間向けの読みやすい表示（配列は1行ずつ表示）
# - **p**: inspect を使って即座に確認（デバッグで最もよく使う）
# - **pp**: ネストした Hash や配列を見やすく整形
sample_hash = { user: "Taro", tags: [:ruby, :debug], profile: { age: 20, admin: false } }
sample_array = [1, 2, 3]

# inspect の戻り値は String クラス
result("sample_hash.inspect.class", sample_hash.inspect.class)
result("sample_hash.inspect", sample_hash.inspect)

# to_s と inspect の違い
# to_s: 人間向けの文字列（配列の場合、要素を連結）
# inspect: 開発者向けの正確な表現（データ構造がわかる）
result("sample_array.to_s", sample_array.to_s)
result("sample_array.inspect", sample_array.inspect)
expected("sample_array.to_s", "123")        # 要素が連結されて "123" になる
expected("sample_array.inspect", "[1, 2, 3]")  # 配列の構造がわかる

# 実際の表示例
puts "puts sample_array:"
puts sample_array  # 配列の各要素が1行ずつ表示される

puts "p sample_array:"
p sample_array     # inspect を使って1行で表示（デバッグ向き）

puts "pp sample_hash:"
pp sample_hash     # ネストした Hash を見やすく整形

note("配列・Hash・独自オブジェクトの中身確認は `inspect` か `p` を使う")
note("複雑にネストした構造は `pp` を使うと階層がわかりやすい")

# ------------------------------------------------------------
# 3) 途中経過を観測してバグ位置を絞る
# ------------------------------------------------------------
section("途中経過を観測してバグ位置を絞る")
# なぜこれを学ぶのか:
# バグを修正する際、「どこで想定外の動作になったか」を特定することが重要です。
# 処理の途中経過を観測することで、問題箇所を素早く絞り込めます。
#
# デバッグの基本戦略:
# 入力 → 変換途中 → 出力 の3点を観測して、どこで期待と異なる結果になったかを確認します。
#
# 何を確認するか:
# `each_with_index` と `p` を使って、配列の各要素の変換前後を記録する方法を学びます。
raw_scores = ["10", "20", nil, "40"]  # 文字列と nil が混在した配列
sanitized_scores = []

# each_with_index: 各要素とそのインデックス（添字）を取得
raw_scores.each_with_index do |raw, idx|
  # 変換前の状態を記録
  p({ step: :before, idx: idx, raw: raw })

  # to_i: 文字列を整数に変換（nil の場合は 0 になる）
  value = raw.to_i
  sanitized_scores << value

  # 変換後の状態を記録
  p({ step: :after, idx: idx, value: value })
end

result("sanitized_scores.inspect", sanitized_scores.inspect)
expected("nil.to_i", "0")
note("nil が混ざると to_i で 0 に変換される。これが意図した動作かを確認する必要がある")

# ------------------------------------------------------------
# 4) 例外時に見る最小セット
# ------------------------------------------------------------
section("例外時に見る最小セット")
# 用語解説:
# - **バックトレース（backtrace）**: 例外が発生した場所までの呼び出し履歴
#
# なぜこれを学ぶのか:
# 例外が発生したとき、すべての情報を見る必要はありません。
# 以下の3つの情報だけで、ほとんどの場合は原因を特定できます:
# 1. 例外クラス（どんな種類のエラーか）
# 2. メッセージ（何が問題だったか）
# 3. バックトレースの最初の数行（どこで発生したか）
#
# 情報を絞ることで、デバッグの速度が上がります。
#
# 何を確認するか:
# rescue で例外オブジェクト（e）から、上記3つの情報を取得する基本パターンを学びます。
def divide_100_by(input)
  # Integer(input): 文字列を整数に変換（変換できない場合は例外が発生）
  100 / Integer(input)
rescue StandardError => e
  # 例外が発生したときに取得すべき3つの情報
  puts "[error] class: #{e.class}"           # 1. 例外クラス
  puts "[error] message: #{e.message}"       # 2. エラーメッセージ
  puts "[error] backtrace top3:"
  puts e.backtrace.first(3)                  # 3. バックトレースの最初の3行
  nil  # エラー時は nil を返す
end

# 正常なケース: "5" を整数に変換して 100 ÷ 5 = 20
result("divide_100_by('5')", divide_100_by("5"))

# 異常なケース: "x" は整数に変換できないので ArgumentError が発生
result("divide_100_by('x')", divide_100_by("x").inspect)
expected("divide_100_by('x')", "nil")

# ------------------------------------------------------------
# 5) 行き詰まった時の順番
# ------------------------------------------------------------
section("行き詰まった時の順番")
# なぜこれを学ぶのか:
# デバッグの手順を事前に決めておくと、毎回迷わずに調査を始められます。
# スキルよりも「決まった手順」を持つことで、再現性の高いデバッグができます。
#
# デバッグの5ステップ:
note("ステップ1: 最小再現入力を作る")
note("  バグを再現できる最も小さなデータを用意する（短い配列、Hash、文字列など）")

note("ステップ2: 入力と出力を `inspect` で確認する")
note("  処理の前後で、データがどう変化したかを正確に記録する")

note("ステップ3: 途中経過を `p({step:, value:})` で記録する")
note("  処理の途中で、どの時点でデータが想定外になったかを確認する")

note("ステップ4: 例外時は3つの情報を取得する")
note("  `e.class`（例外クラス）、`e.message`（メッセージ）、`e.backtrace.first(3)`（バックトレース）")

note("ステップ5: 必要なら `binding.irb` で実行を止めて調査する")
note("  コードの途中で実行を一時停止し、その場で変数を確認できる")
note("  例: if suspicious_condition; binding.irb; end")

# ------------------------------------------------------------
# 6) 理解チェック（3問）
# ------------------------------------------------------------
section("理解チェック")
# このセクションでは、デバッグ出力の理解度を確認します。
# 答えを見る前に、まず自分で考えてみてください。

puts "Q1. `puts [1,2,3]` と `p [1,2,3]` で、どちらがデバッグ向きか。理由を1行で答える。"
puts "Q2. 例外調査で最初に見る3つの情報は何か。"
puts "Q3. `inspect` を使うと何が防げるか（to_s との違いの観点で）。"
puts ""
puts "【解答例】"
puts "A1. `p` がデバッグ向き。`inspect` を使うため、配列の構造が正確にわかる。"
puts "A2. `e.class`（例外クラス）、`e.message`（メッセージ）、`e.backtrace.first(3)`（バックトレース）"
puts "A3. `to_s` だと配列が連結されて構造が失われる（例: [1,2,3].to_s → '123'）が、`inspect` なら構造がわかる。"

puts "\n完了: デバッグ出力とTipsを確認しました。"
puts "Week1-2 の基礎文法は完了です。次は Week3-5（オブジェクトモデル）に進んでください。"
