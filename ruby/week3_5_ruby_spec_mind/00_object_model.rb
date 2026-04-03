# frozen_string_literal: true

# このファイルで学ぶこと:
# - Ruby のオブジェクトモデルと継承チェーンの見え方を確認する。
# なぜ学ぶか:
# - Ruby のメソッド解決はオブジェクトモデル前提で動くため、土台理解がないと応用で詰まるため。
# このファイルを終えるとできること:
# - class/superclass/ancestors を使って、メソッド探索経路を説明できる。

require_relative "../common/output_helper"
extend LearnOutputHelper

# ------------------------------------------------------------
# 0) Week3-5 / Object Model
# ------------------------------------------------------------
section("Week3-5 / Object Model")

# ------------------------------------------------------------
# 1) 公式リンク
# ------------------------------------------------------------
section("公式リンク")
# 学習中に迷ったら、ここに戻って用語を公式定義で確認する。
# 迷ったときは、必ずここに戻って正確な定義を確認してください。
# BasicObject と Object の違い、継承チェーンの仕組みを理解することが重要です。
doc("https://docs.ruby-lang.org/en/3.3/BasicObject.html")
doc("https://docs.ruby-lang.org/en/3.3/Object.html")
doc("https://docs.ruby-lang.org/en/3.3/syntax/modules_and_classes_rdoc.html")

# ------------------------------------------------------------
# 2) ほぼすべてがオブジェクト
# ------------------------------------------------------------
section("ほぼすべてがオブジェクト")
# なぜこれを学ぶのか:
# Ruby では、数値、文字列、配列など、ほぼすべてのデータが「オブジェクト」として扱われます。
# オブジェクトとは「データ（値）と機能（メソッド）を持つもの」です。
#
# この統一された設計により、どんなデータでも同じ考え方でメソッドを呼び出せます。
# 例: `1.class` も `"ruby".class` も同じように `.class` メソッドが使えます。
#
# 補足: if や while などの制御構文はオブジェクトではありませんが、
# 日常的に扱う値（数値、文字列、配列など）はすべてオブジェクトです。
#
# 何を確認するか:
# - `class`: そのオブジェクトの種類（クラス）を返すメソッド
# - `object_id`: そのオブジェクト固有の識別番号（同じオブジェクトかどうかを判別できる）
#
# 注意: object_id の具体的な数値は Ruby の実装（CRuby など）によって異なるため、
# 数値そのものに深い意味はありません。「同じか違うか」の判定に使います。
#
# どう確認するか:
# 様々な値（リテラル）に対して class と object_id を呼び出し、
# すべてがオブジェクトとして振る舞うことを確認します。
values = [1, 3.14, "ruby", :symbol, true, false, nil]
values.each do |v|
  puts "#{v.inspect.ljust(8)} -> class: #{v.class}, object_id: #{v.object_id}"
end
expected("true.class", "TrueClass")
expected("nil.class", "NilClass")

# 補足: 同一性の判定
# 「同じオブジェクトかどうか」を調べるには `equal?` メソッドを使います。
# object_id を直接比較するより、`equal?` を使う方が意図が明確で読みやすいコードになります。
same_ref = "ruby"            # 文字列オブジェクトを作成
alias_ref = same_ref         # 同じオブジェクトを参照（別名をつけただけ）
new_ref = String.new("ruby") # 内容は同じだが、新しい別のオブジェクトを作成

result("same_ref.equal?(alias_ref)", same_ref.equal?(alias_ref)) # 同じオブジェクト → true
result("same_ref.equal?(new_ref)", same_ref.equal?(new_ref))     # 別のオブジェクト → false

# ------------------------------------------------------------
# 3) class と superclass
# ------------------------------------------------------------
section("class と superclass")
# なぜこれを学ぶのか:
# Ruby では、クラスは「親クラス」を持つことができます（継承と呼びます）。
# メソッドが呼ばれたとき、Ruby は「自分のクラス → 親クラス → さらにその親...」と
# 順番にメソッドを探していきます（メソッド探索）。
# この仕組みを理解すると、Ruby の動作を予測しやすくなります。
#
# 用語解説:
# - **class**: オブジェクトが属するクラス（型）を返すメソッド
# - **superclass**: クラスの親クラスを返すメソッド
# - **継承チェーン**: クラスから親クラスへとたどっていく経路
#
# 何を確認するか:
# - 文字列や配列などのオブジェクトが、どのクラスに属しているか
# - そのクラスの親クラスをたどっていくと、最終的に BasicObject に到達すること
# - BasicObject の親クラスは nil（これ以上親がない）であること
#
# 継承チェーンの例:
# String → Object → BasicObject → nil
# Array  → Object → BasicObject → nil
#
# どう確認するか:
# まず、オブジェクトに `class` を呼んで所属クラスを確認します。
# 次に、クラスに `superclass` を繰り返し呼んで、親クラスを順番にたどります。
result("\"ruby\".class", "ruby".class)
result("[1, 2, 3].class", [1, 2, 3].class)
result("String.superclass", String.superclass)
result("Array.superclass", Array.superclass)
result("Object.superclass", Object.superclass)
result("BasicObject.superclass", BasicObject.superclass.inspect)
expected("BasicObject.superclass", "nil")

# ------------------------------------------------------------
# 4) 同値性と同一性
# ------------------------------------------------------------
section("同値性と同一性")
# なぜこれを学ぶのか:
# プログラミングでよくあるバグの1つが「値が同じ」と「同じオブジェクト」を混同することです。
# Ruby では、この2つを明確に区別するために異なるメソッドを用意しています。
#
# 用語解説:
# - **同値性（値が同じ）**: 内容が同じかどうか → `==` で比較
# - **同一性（同じオブジェクト）**: まったく同じ実体かどうか → `equal?` で比較
#
# 例: 双子の兄弟
# - 同値性: 見た目が同じ（内容が同じ）
# - 同一性: 同一人物である（まったく同じ存在）
#
# 何を確認するか:
# 文字列の内容が同じでも、`String.new` で作ると別のオブジェクトになること。
#
# どう確認するか:
# 3つのパターンを比較します:
# - a: 元の文字列オブジェクト
# - b: String.new で新しく作った別オブジェクト（内容は同じ）
# - c: a と同じオブジェクトを参照（別名をつけただけ）
a = "ruby"
b = String.new("ruby")
c = a
result("a == b", a == b)
result("a.equal?(b)", a.equal?(b))
result("a.equal?(c)", a.equal?(c))
expected("a == b", "true")
expected("a.equal?(b)", "false")

# ------------------------------------------------------------
# 5) immediate value の観察
# ------------------------------------------------------------
section("immediate value の観察")
# 用語解説: immediate value（即値）とは
# 通常、オブジェクトはメモリ上の「ヒープ領域」に作られますが、
# 頻繁に使われる値（整数や Symbol など）は、毎回メモリを確保すると遅くなります。
# そこで Ruby は、これらの値を特別な方法で直接表現します（immediate value）。
# これにより、処理速度が向上します。
#
# なぜこれを学ぶのか:
# Ruby の内部実装（特に CRuby）では、整数や Symbol を高速化するために
# 特殊な表現方法を使っています。そのため、object_id に規則性が現れます。
# この仕組みを知ることで、Ruby の動作をより深く理解できます。
#
# 何を確認するか:
# - 整数（Integer）の object_id には規則性があること（CRuby では 2*n+1 の形式）
# - Symbol は同じ名前なら常に同じオブジェクトとして再利用されること
#
# 注意: この挙動は Ruby の実装（CRuby など）に依存するもので、
# Ruby 言語の仕様として保証されているわけではありません。
result("1.object_id", 1.object_id)
result("2.object_id", 2.object_id)
result(":ruby.object_id == :ruby.object_id", :ruby.object_id == :ruby.object_id)
expected("Integer object_id", "2*n+1 の形式で表示される（CRuby）")
note("この規則は処理系実装（主に CRuby）に依存し、Ruby 言語仕様として固定ではない")

# ------------------------------------------------------------
# 6) singleton class
# ------------------------------------------------------------
section("singleton class")
# 用語解説:
# - **特異メソッド（singleton method）**: 特定のオブジェクト1つだけに追加されるメソッド
# - **singleton class（特異クラス）**: 特異メソッドを保持するための特別なクラス
# - **DSL（Domain Specific Language）**: 特定の目的に特化した、書きやすい記法
#
# なぜこれを学ぶのか:
# Ruby では「クラス全体を変更せず、特定のオブジェクト1つだけに機能を追加する」ことができます。
# これは Ruby の柔軟性の核心であり、DSL（特定用途向けの記法）を作る基盤にもなっています。
#
# 例: レストランで例えると
# - 通常のメソッド: 「ハンバーガー」というメニュー（全てのハンバーガーに共通）
# - 特異メソッド: 「この1個のハンバーガーだけチーズ追加」（1つだけカスタマイズ）
#
# 何を確認するか:
# - `str` という1つの文字列オブジェクトだけに `tag` メソッドを追加できること
# - String クラス全体には影響しないこと（他の文字列には `tag` メソッドがない）
#
# どう確認するか:
# singleton_class の instance_methods を調べて、`tag` メソッドが
# その特定のオブジェクトだけに追加されていることを確認します。
#
# 補足: `String.new` を使う理由
# ファイル冒頭の `frozen_string_literal: true` により、文字列リテラル（"ruby" など）は
# 変更不可になります。特異メソッドを安全に追加するため、ここでは String.new を使います。
str = String.new("ruby")

# 特異メソッドの定義: `def オブジェクト名.メソッド名` の形式
# これは String クラス全体ではなく、str という1つのオブジェクトだけにメソッドを追加します。
def str.tag
  "tagged" # Ruby では return を省略できます。最後に評価された式が自動的に返されます。
end
result("str.tag", str.tag)

# 確認: 特異メソッドが正しく定義されているか
# `singleton_class.instance_methods(false)` で、そのオブジェクト固有のメソッド一覧を取得
# `false` を渡すことで、親クラスから継承したメソッドを除外し、追加したメソッドだけを見る
result("str.singleton_class.instance_methods(false).include?(:tag)", str.singleton_class.instance_methods(false).include?(:tag))

# ------------------------------------------------------------
# 7) 理解チェック (3問)
# ------------------------------------------------------------
section("理解チェック (3問)")
# このセクションでは、オブジェクトモデルの理解度を確認します。
# 答えを見る前に、まず自分で考えてみてください。
# 3問とも、1行コードで証明できる状態が合格ライン。

puts "Q1. `a == b` と `a.equal?(b)` の違いを、1行コード付きで説明せよ。"
puts "Q2. `BasicObject.superclass` の返り値を答えよ。"
puts "Q3. 特異メソッドを1つ定義し、所有者が singleton class であることを確認せよ。"
puts ""
puts "【解答例】"
puts "A1. `==` は値比較、`equal?` は同一オブジェクト比較。例: `a='x'; b=String.new('x'); [a==b, a.equal?(b)] #=> [true, false]`"
puts "A2. `nil`"
puts "A3. `s=String.new('x'); def s.tag; :ok; end; s.method(:tag).owner == s.singleton_class #=> true`"

puts "\n完了: Object モデルの基礎と内部挙動を確認しました。"
puts "次のステップ: メソッド可視性（00a_method_visibility.rb）に進んでください。"
