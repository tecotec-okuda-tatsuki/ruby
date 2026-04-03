# frozen_string_literal: true

# このファイルで学ぶこと:
# - block/Proc/lambda の差分（arity、return など）を確認する。
# なぜ学ぶか:
# - 同じ見た目でも return と引数チェックが異なり、制御フロー破壊の原因になるため。
# このファイルを終えるとできること:
# - 用途に応じて block/Proc/lambda を選び、期待した戻り方でコールバックを実装できる。

require_relative "../common/output_helper"
extend LearnOutputHelper

# このファイル全体のテーマ: block / Proc / lambda の仕様差を実行結果で確認する。

# ------------------------------------------------------------
# 0) Week3-5 / Block, Proc, Lambda
# ------------------------------------------------------------
section("Week3-5 / Block, Proc, Lambda")

# ------------------------------------------------------------
# 1) 公式リンク
# ------------------------------------------------------------
# 参照元を固定し、挙動差（arity/return/lambda?）で迷ったときに戻るセクション。
section("公式リンク")
# return/arity/lambda? の挙動差は Proc ドキュメントが一次情報。
# 迷ったときは、必ずここに戻って正確な定義を確認してください。
# 特に Proc と lambda の違い（引数チェック、return の挙動）は重要です。
doc("https://docs.ruby-lang.org/en/3.3/Proc.html")
doc("https://docs.ruby-lang.org/en/3.3/syntax/calling_methods_rdoc.html")
doc("https://docs.ruby-lang.org/en/3.3/Symbol.html")
doc("https://docs.ruby-lang.org/en/3.3/Method.html")

# ブロックをメソッドへ渡す基本（yield）の実行順と安全な呼び出し条件を確認するセクション。

# ------------------------------------------------------------
# 2) block + yield
# ------------------------------------------------------------
section("block + yield")
# 用語解説:
# - **block（ブロック）**: `{ }` または `do...end` で囲まれた処理のかたまり
# - **yield**: メソッド内でブロックを実行するキーワード
# - **block_given?**: ブロックが渡されているかを確認するメソッド
#
# なぜこれを学ぶのか:
# Ruby では「メソッドに処理を渡す」という考え方が中心にあります。
# ブロックはその核となる機能で、each、map などの標準メソッドもブロックを前提に設計されています。
# Ruby が block と Proc の2種類を持つ理由は用途分離です。
# - block: メソッド呼び出し時だけ使う処理を、その場で渡すための文法
# - Proc: 処理を保存・再利用・引数として受け渡しするためのオブジェクト
#
# 何を確認するか:
# - `yield` で呼び出し元ブロックが実行されること
# - `block_given?` でブロック未指定時の LocalJumpError を回避できること
#
# どう確認するか:
# `around { ... }` を1回実行し、`before -> inside block -> after` の順序で出力されるか確認する。
#
# 重要なポイント:
# yield はブロックが渡されていないと LocalJumpError という例外が発生します。
# そのため、block_given? で事前にチェックするのが安全です。
def around
  puts "before"
  yield if block_given?  # ブロックが渡されていれば実行
  puts "after"
end

# ブロックを渡してメソッドを呼び出す
around { puts "inside block" }

# 実行順序:
# 1. "before" が表示される
# 2. yield でブロック内の処理が実行され、"inside block" が表示される
# 3. "after" が表示される
expected("出力順", "before -> inside block -> after")

# map の中身を理解するために、yield で同じ流れを再現する。
# 各要素を yield へ渡し、戻り値を新しい配列へ積む。
def map_like(array)
  mapped = []
  array.each do |item|
    converted = yield(item)
    mapped << converted
  end
  mapped
end

# ブロックが「1要素ずつ受け取り -> 変換して返す」動きになることを確認する。
step_log = []
map_like_result = map_like([1, 2, 3]) do |n|
  step_log << "yield input=#{n}"
  n * n
end

result("map_like([1, 2, 3]) { |n| n * n }", map_like_result.inspect)
result("step_log", step_log.inspect)
expected("map_like([1, 2, 3]) { |n| n * n }", "[1, 4, 9]")
expected("step_log", "[\"yield input=1\", \"yield input=2\", \"yield input=3\"]")

# Proc と lambda の共通点（call できる）と差分（lambda? 判定）を確認するセクション。

# ------------------------------------------------------------
# 3) Proc と lambda
# ------------------------------------------------------------
section("Proc と lambda")
# 用語解説:
# - **Proc**: 処理をオブジェクト化したもの（引数チェックが緩い）
# - **lambda**: Proc の一種だが、より厳密な動作をする（引数チェックが厳しい）
# - **DSL（Domain Specific Language）**: 特定用途向けの記法
#
# なぜこれを学ぶのか:
# Ruby には「処理をオブジェクトとして扱う」方法が2種類あります:
# - **Proc**: 柔軟で緩い（DSL などで使われる）
# - **lambda**: 厳密で関数的（通常の関数のように使う）
#
# 使い分けのポイント:
# - DSL や柔軟な処理: Proc
# - 厳密な引数チェックが必要な関数: lambda
#
# 何を確認するか:
# 見た目は同じ `call` メソッドで呼び出せますが、
# `lambda?` メソッドで判別でき、挙動も異なることを確認します。
#
# どう確認するか:
# 同じ入力 `10` を Proc/lambda の両方へ渡して結果を比較し、
# その後 `lambda?` の真偽値を並べて表示する。
double_proc = Proc.new { |x| x * 2 }  # Proc の作成

# lambda の作成: `->(x) { ... }` は短縮記法
# 完全な形式: `lambda { |x| x * 2 }` と同じ意味
double_lambda = ->(x) { x * 2 }

# どちらも call メソッドで呼び出せる
result("double_proc.call(10)", double_proc.call(10))
result("double_lambda.call(10)", double_lambda.call(10))

# lambda? メソッドで判別できる
result("double_proc.lambda?", double_proc.lambda?)     # false（Proc）
result("double_lambda.lambda?", double_lambda.lambda?) # true（lambda）

# 引数個数（arity）に対する Proc/lambda の厳密性の差を確認するセクション。

# ------------------------------------------------------------
# 4) 引数チェックの差
# ------------------------------------------------------------
section("引数チェックの差")
# 用語解説:
# - **arity（アリティ）**: メソッドや Proc が受け取る引数の数
#
# なぜこれを学ぶのか:
# 仕様を理解しないと、呼び出し側で引数不足が起きたときに
# 「nil で続行されるのか」「即例外になるのか」を読み違える。
#
# Proc と lambda の最大の違いの1つ: 引数チェックの厳密さ
# - **Proc**: 引数が足りなくても nil で埋める（緩い）
# - **lambda**: 引数の数が合わないと ArgumentError を発生させる（厳密）
#
# 何を確認するか:
# - Proc は不足引数を `nil` で補完して実行できること
# - lambda は不足引数で `ArgumentError` になること
#
# どう確認するか:
# 同じ「2引数を要求する定義」に対して1引数だけ渡し、戻り値と例外クラスを比較する。

loose = Proc.new { |x, y| [x, y] }  # Proc: 引数2個を期待
strict = ->(x, y) { [x, y] }        # lambda: 引数2個を厳密に要求

# Proc: 引数1個しか渡さなくても動く（足りない引数は nil になる）
result("loose.call(1)", loose.call(1).inspect)

# lambda: 引数の数が合わないと ArgumentError が発生
begin
  strict.call(1)  # 引数2個必要なのに1個しか渡していない
rescue ArgumentError => e
  result("strict.call(1)", e.class)
end

expected("loose.call(1)", "[1, nil]")      # Proc は nil で埋める
expected("strict.call(1)", "ArgumentError") # lambda はエラー

# `return` が外側メソッドへ影響する範囲（Proc/lambda）を比較するセクション。

# ------------------------------------------------------------
# 5) return の挙動差
# ------------------------------------------------------------
section("return の挙動差")
# 用語解説:
# - **non-local return**: ブロックや Proc の `return` が外側メソッドまで脱出する挙動
#
# なぜこれを学ぶのか:
# Proc と lambda のもう1つの重要な違いは、`return` の挙動です。
# この違いを理解しないと、意図せずメソッド全体を抜けてしまうバグが発生します。
#
# return の挙動の違い:
# - **Proc 内の return**: 外側のメソッドから脱出する（メソッド全体を抜ける）
# - **lambda 内の return**: lambda 自身からだけ脱出する（メソッドは継続）
#
# 何を確認するか:
# 実際にコードを動かして、return の挙動の違いを確認します。
#
# どう確認するか:
# `proc_return_demo` と `lambda_return_demo` を同じ形式で呼び、
# Proc 側は早期脱出、lambda 側はメソッド継続になることを出力で確認する。
def proc_return_demo
  p = Proc.new { return "proc でメソッドを脱出" }
  p.call  # ここで return が実行されると、メソッド全体から脱出する
  "ここには来ない"  # この行は実行されない
end

def lambda_return_demo
  l = -> { return "lambda からだけ return" }
  value = l.call  # lambda 内の return は lambda だけを抜ける
  "メソッド継続: #{value}"  # この行は実行される
end

# Proc の場合: "proc でメソッドを脱出" が返る（メソッド全体を抜ける）
result("proc_return_demo", proc_return_demo)

# lambda の場合: "メソッド継続: lambda からだけ return" が返る（メソッドは継続）
result("lambda_return_demo", lambda_return_demo)

# closure が「作成時のローカル変数」を保持することを確認するセクション。

# ------------------------------------------------------------
# 6) closure の確認
# ------------------------------------------------------------
section("closure の確認")
# 用語解説:
# - **closure（クロージャ）**: 関数が作成された時点の環境（変数）を保持する仕組み
#
# なぜこれを学ぶのか:
# Proc や lambda は、作成された時点のローカル変数を「閉じ込めて」保持します。
# これにより、メソッドが終了した後も、その時の変数の値を使い続けられます。
#
# 何を確認するか:
# gen_times メソッドで作った Proc が、それぞれ異なる factor の値を保持していることを確認します。
#
# どう確認するか:
# `gen_times(3)` と `gen_times(5)` を別々に作成し、同じ入力 `4` に対する結果を比較する。

def gen_times(factor)
  # Proc.new で作成した Proc は、この時点の factor の値を保持する
  Proc.new { |n| n * factor }
end

times3 = gen_times(3)  # factor = 3 を保持する Proc
times5 = gen_times(5)  # factor = 5 を保持する Proc

# それぞれの Proc は、作成時の factor を使って計算する
result("times3.call(4)", times3.call(4))  # 4 * 3 = 12
result("times5.call(4)", times5.call(4))  # 4 * 5 = 20

expected("times3.call(4)", "12")

# 実務コードで頻出する糖衣構文を、展開形に戻して読めるようにするセクション。

# ------------------------------------------------------------
# 7) よく使う短縮構文まとめ
# ------------------------------------------------------------
section("よく使う短縮構文まとめ")
# 用語解説:
# - **糖衣構文（syntactic sugar）**: 同じ意味をより短く書くための記法
#
# なぜこれを学ぶのか:
# Ruby には、同じ意味をより短く書ける記法（糖衣構文）がたくさんあります。
# これらを知らないと、実務コードを読むときに混乱してしまいます。
# 短縮形と展開形の対応を覚えることで、どんなコードでも読めるようになります。
#
# 何を確認するか:
# よく使われる4つの短縮構文と、その展開形を確認します。
#
# どう確認するか:
# 4つの短縮記法を「短縮形 -> 展開形」のペアで並べ、意味が一致することを目視確認する。
# `&` は block と Proc を接続するための変換記号です。
# - 呼び出し側 `method(&obj)`: `obj.to_proc` を呼んで「オブジェクト -> ブロック」変換
# - 定義側 `def method(&blk)`: 渡されたブロックを `Proc` として受け取る

# 1. `&:method` 記法（Symbol#to_proc）
# `numbers.select(&:odd?)` は、内部的には次の流れでブロック化される。
# 1) `:odd?.to_proc` で Proc を作る
# 2) `select(&proc)` として渡す
# 3) 各要素に対して `odd?` を呼ぶ
numbers = [1, 2, 3, 4, 5]
odd_short = numbers.select(&:odd?)
odd_expanded = numbers.select { |n| n.odd? }
odd_proc = :odd?.to_proc

result("numbers.select(&:odd?)", odd_short.inspect)
result("numbers.select { |n| n.odd? }", odd_expanded.inspect)
result(":odd?.to_proc.call(3)", odd_proc.call(3))
result("odd_short == odd_expanded", odd_short == odd_expanded)
expected("numbers.select(&:odd?)", "[1, 3, 5]")
expected("odd_short == odd_expanded", "true")

# `&obj` は `obj.to_proc` を呼んでブロックへ変換する。
class StartsWith
  def initialize(prefix)
    @prefix = prefix
  end

  def to_proc
    prefix = @prefix
    Proc.new { |str| str.start_with?(prefix) }
  end
end

words = %w[ruby rails python]
result("words.select(&StartsWith.new('r'))", words.select(&StartsWith.new("r")).inspect)
expected("words.select(&StartsWith.new('r'))", "[\"ruby\", \"rails\"]")

# `def` で定義したメソッドは Method オブジェクトとして取り出せる。
# Method#to_proc で Proc 化すると、`&` でブロックとして渡せる。
def double_from_def(n)
  n * 2
end

double_method = method(:double_from_def)
double_proc = double_method.to_proc

result("method(:double_from_def).class", double_method.class)
result("double_method.to_proc.class", double_proc.class)
result("double_proc.call(5)", double_proc.call(5))
result("[1, 2, 3].map(&method(:double_from_def))", [1, 2, 3].map(&method(:double_from_def)).inspect)
expected("double_proc.call(5)", "10")
expected("[1, 2, 3].map(&method(:double_from_def))", "[2, 4, 6]")

# 2. Symbol を使った reduce
result("`reduce(0, :+)` の展開", "reduce(0) { |acc, n| acc + n }")

# 3. lambda の短縮記法
result("`->(x) { x * 2 }` の展開", "lambda { |x| x * 2 }")

# 4. Hash の Symbol キー短縮記法
result("`{ name: 'Taro' }` のキー", ":name という Symbol キー（{ :name => 'Taro' } の短縮形）")

# 3問で arity / return / closure を再現できるかを確認するセクション。

# ------------------------------------------------------------
# 8) 理解チェック (3問)
# ------------------------------------------------------------
section("理解チェック (3問)")
# 用語解説:
# - **理解チェック**: 学んだ仕様を、実行可能な最小コードで再現できるか確認する手順
#
# なぜこれを学ぶのか:
# Proc/lambda の差は暗記より再現が重要で、実行せずに覚えると混同しやすい。
#
# 何を確認するか:
# - `lambda?` 判定
# - arity エラー条件
# - closure の保持挙動
#
# どう確認するか:
# 3問とも先に自分の答えを `irb` で実行し、解答例と同じ結果になるか確認する。

puts "Q1. `Proc.new` と `->` で `lambda?` はどう変わるか答えよ。"
puts "Q2. `strict.call(1)` が例外になる理由を答えよ。"
puts "Q3. closure を示す最短コードを1つ書け。"
puts ""
puts "【解答例】"
puts "A1. `Proc.new {}` は `lambda? #=> false`、`-> {}` は `lambda? #=> true`。"
puts "A2. `strict` は lambda で arity が厳密なため、必要引数2個に対して1個しか渡していないから。"
puts "A3. 例: `factor=3; f=->(n){ n*factor }; f.call(4) #=> 12`"

puts "\n完了: block/Proc/lambda の仕様差を確認しました。"
puts "次のステップ: メソッド探索と特異クラス（02_method_lookup_and_eigenclass.rb）に進んでください。"
