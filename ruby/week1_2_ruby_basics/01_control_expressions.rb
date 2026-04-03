# frozen_string_literal: true

# このファイルで学ぶこと:
# - if/unless/case など制御構文の分岐ルールと使い分けを確認する。
# なぜ学ぶか:
# - 条件分岐の書き方を誤ると、想定外の経路に処理が進んで不具合になるため。
# このファイルを終えるとできること:
# - 入力条件ごとに分岐を設計し、case/in を含む分岐ロジックを実装できる。

require_relative "../common/output_helper"
extend LearnOutputHelper

# ------------------------------------------------------------
# 0) Week1-2 / Control Expressions（制御構文）
# ------------------------------------------------------------
section("Week1-2 / Control Expressions")

# ------------------------------------------------------------
# 1) 公式リンク
# ------------------------------------------------------------
section("公式リンク")
# 制御構文の仕様は、この公式ページで網羅されています。
# 迷ったときは、必ずここに戻って正確な定義を確認してください。
doc("https://docs.ruby-lang.org/en/3.3/syntax/control_expressions_rdoc.html")

# ------------------------------------------------------------
# 2) if / elsif / else / unless
# ------------------------------------------------------------
section("if / elsif / else / unless")
# なぜこれを学ぶのか:
# プログラムでは「条件によって処理を変える」ことが頻繁にあります。
# Ruby の制御構文は「式として値を返す」特徴があり、これが他言語と異なる点です。
#
# Ruby の設計思想:
# Ruby では、if/case などの制御構文も「式」として扱われ、値を返します。
# これにより、`grade = if score >= 90 then "A" ...` のように、
# 条件分岐の結果を直接変数に代入できます（簡潔で読みやすいコード）。
#
# 用語解説:
# - **if**: 条件が真（true）のときに実行
# - **elsif**: 前の条件が偽で、この条件が真のときに実行
# - **else**: すべての条件が偽のときに実行
# - **unless**: if の反対（条件が偽のときに実行）
#
# 何を確認するか:
# - if 式が値を返すこと
# - elsif で複数条件を順番にチェックできること
# - unless が「〜でなければ」という否定条件で使えること
score = 78

# if 式は値を返すため、変数に直接代入できます
# これは Ruby の「すべてが式」という設計思想の表れです
grade =
  if score >= 90
    "A"  # この値が grade に代入される
  elsif score >= 70
    "B"  # 70以上90未満なら、この値が返る
  else
    "C"  # それ以外
  end

result("grade", grade)
expected("grade", "B")

# unless: if の反対（「〜でなければ」）
# `unless score < 60` は「score が 60 未満でなければ」→「60 以上なら」という意味
# 注意: unless は否定条件なので、複雑な条件では読みにくくなります
#       シンプルな条件のときだけ使うのがおすすめです
result("unless score < 60", (unless score < 60 then "pass" else "retry" end))

# ------------------------------------------------------------
# 3) case / when
# ------------------------------------------------------------
section("case / when")
# なぜこれを学ぶのか:
# 複数の条件を if/elsif で書くと、コードが縦に長くなって読みにくくなります。
# case/when を使うと、「値による分岐」を簡潔に書けます。
#
# Ruby の設計思想:
# case 式も値を返すため、変数に直接代入できます。
# また、when には複数の値や範囲（Range）を指定でき、柔軟な分岐が可能です。
#
# 用語解説:
# - **case**: 分岐の対象となる値を指定
# - **when**: マッチする条件を指定（複数指定可能）
# - **else**: どの when にもマッチしなかったときの処理
#
# 何を確認するか:
# - case 式が値を返すこと
# - when に複数の値を指定できること（カンマ区切り）
lang = :ruby

# case 式も値を返すため、変数に直接代入できます
category =
  case lang
  when :ruby, :python  # カンマで複数の値を指定できる
    "scripting"  # :ruby または :python にマッチしたら、この値が返る
  when :go
    "compiled"
  else
    "unknown"  # どの when にもマッチしなかったときの値
  end

result("category", category)
expected("category", "scripting")

# ------------------------------------------------------------
# 4) while / until / loop / break / next
# ------------------------------------------------------------
section("while / until / loop")
# なぜこれを学ぶのか:
# 繰り返し処理は、プログラミングの基本です。
# Ruby では、while/until/loop などの繰り返し構文と、
# break/next などの制御キーワードを組み合わせて、柔軟な繰り返しを実現します。
#
# Ruby の設計思想:
# Ruby では、繰り返しには「イテレータ」（each, times など）を使うのが一般的です。
# while/until は、条件が複雑な場合や、無限ループを作りたい場合に使います。
# loop は「無限ループ」を作る専用メソッドで、break で抜けるのが前提です。
#
# 用語解説:
# - **while**: 条件が真の間、繰り返す
# - **until**: 条件が真になるまで繰り返す（while の反対）
# - **loop**: 無限ループを作るメソッド（break で抜ける）
# - **break**: ループを抜ける
# - **next**: 次の繰り返しにスキップ（continue に相当）
#
# 何を確認するか:
# - while で条件が真の間、繰り返せること
# - until で条件が真になるまで繰り返せること
# - loop で無限ループを作り、break で抜けられること
# - next で次の繰り返しにスキップできること

# while: 条件が真の間、繰り返す
i = 0
while_values = []
while i < 3  # i が 3 未満の間、繰り返す
  while_values << i  # 配列に i を追加
  i += 1  # i をインクリメント
end
result("while_values", while_values.inspect)

# until: 条件が真になるまで繰り返す（while の反対）
j = 3
until_values = []
until j.zero?  # j が 0 になるまで繰り返す
  until_values << j
  j -= 1  # j をデクリメント
end
result("until_values", until_values.inspect)

# loop: 無限ループを作るメソッド
# break で抜けるのが前提です
loop_values = []
k = 0
loop do
  k += 1
  next if k == 2  # k が 2 のときはスキップ（配列に追加しない）
  loop_values << k
  break if k >= 4  # k が 4 以上になったらループを抜ける
end
result("loop_values", loop_values.inspect)
expected("loop_values", "[1, 3, 4]")

note("next は「次の繰り返しにスキップ」、break は「ループを抜ける」です。")

# ------------------------------------------------------------
# 5) 理解チェック（3問）
# ------------------------------------------------------------
section("理解チェック (3問)")
# このセクションでは、制御構文の理解度を確認します。
# 答えを見る前に、まず自分で考えてみてください。

puts "Q1. `if` 式は値を返すか。返すなら例を1つ示せ。"
puts "Q2. `while` と `until` の条件の違いを説明せよ。"
puts "Q3. `loop do` の終了に使うキーワードを答えよ。"
puts ""
puts "【解答例】"
puts "A1. 返す。例: `x = if true then 1 else 2 end` → x は 1 になる"
puts "A2. `while` は条件が真の間繰り返し、`until` は条件が真になるまで繰り返す。"
puts "A3. `break`"

puts "\n完了: 制御構文の基本を確認しました。"
puts "次のステップ: メソッド定義と呼び出し（02_methods_and_calling.rb）に進んでください。"
