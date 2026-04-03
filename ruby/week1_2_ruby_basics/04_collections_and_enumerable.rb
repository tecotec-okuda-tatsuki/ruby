# frozen_string_literal: true

# このファイルで学ぶこと:
# - Array/Hash/String と Enumerable を使った反復処理の基本を確認する。
# なぜ学ぶか:
# - 配列・ハッシュ処理は業務コードの大半を占め、反復処理の設計ミスが性能と可読性を悪化させるため。
# このファイルを終えるとできること:
# - map/select/reduce を使ってデータ整形を手続き的ループなしで書ける。

require_relative "../common/output_helper"
extend LearnOutputHelper

# ------------------------------------------------------------
# 0) Week1-2 / Array, Hash, String, Enumerable
# ------------------------------------------------------------
section("Week1-2 / Array, Hash, String, Enumerable")

# ------------------------------------------------------------
# 1) 公式リンク
# ------------------------------------------------------------
section("公式リンク")
# Enumerable メソッドの仕様は Array ではなく Enumerable 側で定義される。
# 迷ったときは、必ずここに戻って正確な定義を確認してください。
# 特に Enumerable の日本語ドキュメントは、メソッドの使い方が詳しく書かれています。
doc("https://docs.ruby-lang.org/en/3.3/Array.html")
doc("https://docs.ruby-lang.org/en/3.3/Enumerable.html")
doc("https://docs.ruby-lang.org/en/3.3/Enumerator.html")
doc("https://docs.ruby-lang.org/en/3.3/Kernel.html#method-i-to_enum")
doc("https://docs.ruby-lang.org/en/3.3/Kernel.html#method-i-enum_for")
doc("https://docs.ruby-lang.org/en/3.3/Object.html")
doc("https://docs.ruby-lang.org/ja/latest/class/Enumerable.html")
doc("https://docs.ruby-lang.org/en/3.3/Symbol.html")

# ------------------------------------------------------------
# 2) Array + Enumerable
# ------------------------------------------------------------
section("Array + Enumerable")
# 用語解説:
# - **Array（配列）**: 複数の値を順番に並べて保持するデータ構造（例: [1, 2, 3]）
# - **Enumerable（列挙可能）**: 要素を1つずつ取り出せるコレクションに共通の機能を提供するモジュール
# - **モジュール**: 複数のクラスで共有できる機能のまとまり
#
# Enumerable とは:
# `each` メソッド（要素を1つずつ取り出す機能）を持つオブジェクトに対して、
# 便利なメソッド群（map、select、reduce など）を提供するモジュールです。
#
# 重要なポイント:
# `map`、`select`、`reduce` などは Array 専用のメソッドではなく、
# Enumerable モジュール由来のメソッドです。つまり、Array 以外のコレクション
# （Hash、Range など）でも同じメソッドが使えます。
#
# なぜこれを学ぶのか:
# Ruby では「コレクション（複数要素を持つデータ）の共通操作」を Enumerable にまとめています。
# これにより、Array でも Hash でも同じ考え方でデータを操作できるため、学習コストが下がります。
#
# コレクションとは: 複数の要素を持ち、`each` で順に取り出せるオブジェクト
# 例: Array（配列）、Hash（ハッシュ）、Range（範囲）など
#
# 何を確認するか:
# 以下の3つの重要なメソッドの役割を理解します:
# - **map**: 各要素を変換して新しい配列を作る
# - **select**: 条件に合う要素だけを抽出する
# - **reduce**: 全要素を1つの値にまとめる（集約）
numbers = [1, 2, 3, 4, 5]

# 1. map: 各要素を変換
# `{ |n| n * 2 }` はブロックと呼ばれる処理のかたまり
# `|n|` は各要素を受け取る変数（ブロック引数）
# `n * 2` は各要素を2倍にする処理
# 結果: [2, 4, 6, 8, 10]
result("numbers.map { |n| n * 2 }", numbers.map { |n| n * 2 }.inspect)

# 2. select: 条件に合う要素を抽出
# `&:odd?` は `{ |n| n.odd? }` の短縮記法（詳しくは後述）
# `odd?` は奇数かどうかを判定するメソッド
# 結果: [1, 3, 5]（奇数だけが残る）
result("numbers.select(&:odd?)", numbers.select(&:odd?).inspect)

# 3. reduce: 全要素を1つの値に集約
# `reduce(0, :+)` は「0から始めて、全要素を足し算していく」という意味
# `:+` は「足し算メソッド `+` を Symbol で表現したもの」
# 処理の流れ: 0 + 1 + 2 + 3 + 4 + 5 = 15
result("numbers.reduce(0, :+)", numbers.reduce(0, :+))

expected("numbers.select(&:odd?)", "[1, 3, 5]")

# ------------------------------------------------------------
# 3) ブロック未指定時は Enumerator
# ------------------------------------------------------------
section("ブロック未指定時は Enumerator")
# 用語解説:
# - **Enumerator（列挙子）**: 「まだ実行していない反復処理」を表すオブジェクト
# - **遅延評価**: 必要になるまで計算を実行しない仕組み
#
# なぜこれを学ぶのか:
# Ruby では、処理を「すぐ実行する」だけでなく「後で実行するために保持しておく」ことができます。
# これにより、以下のような柔軟な操作が可能になります:
# - 遅延評価: 必要になるまで計算しない
# - メソッドチェーン: 複数の処理をつなげる
# - 再利用: 同じ処理を何度も使う
#
# Enumerator の役割:
# 「処理の手順」をオブジェクトとして保持し、後から実行できるようにします。
# 例: `each`、`with_index`、`next` などで、1つずつ取り出したり、
# 別の Enumerable メソッドにつないだりできます。
#
# 何を確認するか:
# - map にブロックを渡さないと Enumerator が返り、後から実行できること
# - to_enum / enum_for で直接 Enumerator を作れること（map を挟まなくてよい）
# - `map(ブロックなし)` と `to_enum(:each)` では `each` 実行時の動きが異なること
#
# 重要な違い:
# - `enum = numbers`: 配列そのものを参照（処理の手順は保持されない）
# - `enum = numbers.map`: 「map で変換する」という手順を持つ Enumerator を取得
#   必要なタイミングで `with_index` などをつないで実行できる

enum = numbers.map  # ブロックを渡さないと Enumerator が返る
each_enum = numbers.to_enum  # :each を Enumerator 化（変換処理は保持しない）
result("numbers.class", numbers.class)
result("numbers.map.class", enum.class)
result("numbers.to_enum.class", numbers.to_enum.class)
result("numbers.enum_for.class", numbers.enum_for.class)
result("'ruby'.to_enum(:each_char).to_a", "ruby".to_enum(:each_char).to_a.inspect)

# `with_index` は各要素に添字（インデックス）を付けて渡す
# `|n, i|` の `n` は要素、`i` は添字（0から始まる）
# 例: n=1, i=0 のとき 1+0=1、n=2, i=1 のとき 2+1=3...
result("enum.with_index { |n, i| n + i }", enum.with_index { |n, i| n + i }.inspect)
result("enum.each { |n| n * 10 }", enum.each { |n| n * 10 }.inspect)
result("each_enum.each { |n| n * 10 }", each_enum.each { |n| n * 10 }.inspect)

expected("numbers.class", "Array")
expected("numbers.map.class", "Enumerator")
expected("numbers.to_enum.class", "Enumerator")
expected("'ruby'.to_enum(:each_char).to_a", "[\"r\", \"u\", \"b\", \"y\"]")
expected("enum.each { |n| n * 10 }", "[10, 20, 30, 40, 50]")
expected("each_enum.each { |n| n * 10 }", "[1, 2, 3, 4, 5]")
note("`numbers.map` の時点では計算されず、`with_index { ... }` を渡した瞬間に初めて評価される")
note("`enum = numbers.map` は「map の変換手順」を持つ Enumerator。`enum.each { ... }` で変換結果の配列を返す")
note("`each_enum = numbers.to_enum` は「numbers.each の列挙手順」を持つ Enumerator。`each_enum.each { ... }` は元の要素列を辿る")
note("Enumerator は `to_enum`（`enum_for` は別名）でも取得できるため、`map` は必須ではない")

# ------------------------------------------------------------
# 4) Enumerator 便利メソッド一覧
# ------------------------------------------------------------
section("Enumerator 便利メソッド一覧")

# 何を作るか:
# 「メソッド / 用途 / 参照」を 1 か所で確認できる一覧を作る。
puts "メソッド | 用途 | 参照"
puts "with_index | 要素に添字を付ける（開始値指定可） | https://docs.ruby-lang.org/en/3.3/Enumerator.html#method-i-with_index"
puts "with_object | 外部オブジェクトを持ち回って変換する | https://docs.ruby-lang.org/en/3.3/Enumerator.html#method-i-with_object"
puts "next | 次の要素を1件取り出す（末尾で StopIteration） | https://docs.ruby-lang.org/en/3.3/Enumerator.html#method-i-next"
puts "peek | 次の要素を先読みする（位置は進めない） | https://docs.ruby-lang.org/en/3.3/Enumerator.html#method-i-peek"
puts "rewind | 走査位置を先頭に戻す | https://docs.ruby-lang.org/en/3.3/Enumerator.html#method-i-rewind"
puts "next_values | 次の yield 値を配列で受け取る | https://docs.ruby-lang.org/en/3.3/Enumerator.html#method-i-next_values"

# 実行例:
word_enum = %w[ruby rails rack].each
result('word_enum.with_index(1).map { |word, idx| "#{idx}:#{word}" }',
       word_enum.with_index(1).map { |word, idx| "#{idx}:#{word}" }.inspect)
result("word_enum.with_object([]) { |word, acc| acc << word.upcase }",
       word_enum.with_object([]) { |word, acc| acc << word.upcase }.inspect)

external_enum = [10, 20, 30].each
result("external_enum.next", external_enum.next)
result("external_enum.peek", external_enum.peek)
result("external_enum.next", external_enum.next)
external_enum.rewind
result("external_enum.next after rewind", external_enum.next)

pair_enum = Enumerator.new do |yielder|
  yielder.yield("alice", 20)
  yielder.yield("bob", 30)
end
result("pair_enum.next_values", pair_enum.next_values.inspect)
result("pair_enum.next_values", pair_enum.next_values.inspect)

exhausted_enum = [1].each
exhausted_enum.next
stop_iteration_class = begin
  exhausted_enum.next
rescue StopIteration => e
  e.class
end
result("exhausted_enum.next (exhausted)", stop_iteration_class)

expected("word_enum.with_object([]) { |word, acc| acc << word.upcase }", "[\"RUBY\", \"RAILS\", \"RACK\"]")
expected("external_enum.next after rewind", "10")
expected("pair_enum.next_values", "[\"alice\", 20] -> [\"bob\", 30]")
expected("exhausted_enum.next (exhausted)", "StopIteration")

note("`next` と `peek` と `rewind` は外部イテレータとして順番制御するときに使う")
note("`with_index` と `with_object` は内部イテレータで変換処理を書くときに使う")

# ------------------------------------------------------------
# 5) Hash と Symbol キー
# ------------------------------------------------------------
section("Hash と Symbol キー")
# 用語解説:
# - **Hash（ハッシュ）**: キーと値のペアでデータを保持する構造（他の言語では辞書、マップとも呼ばれる）
# - **Symbol（シンボル）**: `:name` のように `:` で始まる識別子。文字列より軽量で比較が高速
# - **糖衣構文（シンタックスシュガー）**: 同じ意味をより簡潔に書ける記法
#
# なぜこれを学ぶのか:
# Ruby では、設定値やオプションを Hash で渡すことが多く、
# そのキーには Symbol がよく使われます。理由は以下の通りです:
# - 識別子として軽量（メモリ効率が良い）
# - 比較が高速
# - 同じ名前の Symbol は常に同じオブジェクト（再利用される）
#
# 何を確認するか:
# `name: "Taro"` という記法が、実は `{ :name => "Taro" }` の省略形であること。
# この `key: value` 形式は Symbol キーの糖衣構文（簡潔な書き方）です。
user = { name: "Taro", age: 20, admin: false }  # name: は実は :name => の省略形

# Hash から値を取り出すには、キーを指定します
result("user[:name]", user[:name])

# Hash の全キーを取得
result("user.keys", user.keys.inspect)

# transform_keys: 全キーを変換する
# `&:to_s` は `{ |k| k.to_s }` の短縮記法
# Symbol キーを文字列キーに変換（:name → "name"）
result("user.transform_keys(&:to_s)", user.transform_keys(&:to_s).inspect)

# ------------------------------------------------------------
# 6) &:odd? の中身
# ------------------------------------------------------------
section("&:odd? の中身")
# 用語解説:
# - **Proc**: 処理のかたまりをオブジェクトとして扱えるようにしたもの
# - **to_proc**: Symbol をブロック（処理）に変換するメソッド
#
# なぜこれを学ぶのか:
# `&:odd?` のような短縮記法は、Ruby でよく見かける書き方です。
# これは「魔法」ではなく、Symbol の `to_proc` メソッドを使った仕組みです。
# 内部の仕組みを理解することで、同じパターンを自分でも使えるようになります。
#
# 何を確認するか:
# `&:odd?` が実際にどう動いているかを、段階的に確認します。
#
# 仕組みの解説:
# 1. `:odd?` は Symbol オブジェクト
# 2. `:odd?.to_proc` で Proc オブジェクトに変換
# 3. `&` を付けることでブロックとして渡される
#
# つまり:
# `numbers.select(&:odd?)` は `numbers.select { |n| n.odd? }` と同じ意味

# Proc オブジェクトを引数として受け取って判定に使うメソッド。
def select_with_predicate(items, predicate_proc)
  items.select { |item| predicate_proc.call(item) }
end

# ステップ1: Symbol を Proc に変換
odd_proc = :odd?.to_proc
result(":odd?.to_proc.class", odd_proc.class)

# ステップ2: Proc を呼び出して動作確認
result("odd_proc.call(3)", odd_proc.call(3))  # 3は奇数 → true
result("odd_proc.call(4)", odd_proc.call(4))  # 4は偶数 → false

# ステップ3: Proc を Enumerable に渡して実際に使う
manual_proc = proc { |n| n.odd? }
result("numbers.select(&manual_proc)", numbers.select(&manual_proc).inspect)
result("numbers.select(&odd_proc)", numbers.select(&odd_proc).inspect)
result("select_with_predicate(numbers, odd_proc)", select_with_predicate(numbers, odd_proc).inspect)
result("numbers.select(&:odd?)", numbers.select(&:odd?).inspect)

expected("odd_proc.call(3)", "true")
expected("numbers.select(&manual_proc)", "[1, 3, 5]")
expected("numbers.select(&odd_proc)", "[1, 3, 5]")
expected("select_with_predicate(numbers, odd_proc)", "[1, 3, 5]")
expected("numbers.select(&:odd?)", "[1, 3, 5]")
note("`&proc_obj` は Proc をブロックとして渡す記法")
note("`:odd?.to_proc` で作った Proc と `proc { |n| n.odd? }` は同じ判定に使える")

# ------------------------------------------------------------
# 7) 理解チェック（3問）
# ------------------------------------------------------------
section("理解チェック (3問)")
# このセクションでは、コレクションと Enumerable の理解度を確認します。
# 答えを見る前に、まず自分で考えてみてください。
# 「何が返るか」をその場で予測してから実行することが、理解を深める鍵です。

puts "Q1. `map` にブロックを渡さないときの戻り値クラスを答えよ。"
puts "Q2. `&:odd?` が何の短縮記法か、展開後のコードで答えよ。"
puts "Q3. `reduce(0, :+)` が返す値を、`[1,2,3,4,5]` で答えよ。"
puts ""
puts "【解答例】"
puts "A1. `Enumerator`"
puts "A2. `numbers.select(&:odd?)` は `numbers.select { |n| n.odd? }` の短縮。"
puts "A3. `15`（0 + 1 + 2 + 3 + 4 + 5 = 15）"

puts "\n完了: コレクションと Enumerable の仕様を確認しました。"
puts "次のステップ: スコープ・クラス・モジュール・例外（05_scope_class_module_exception.rb）に進んでください。"
