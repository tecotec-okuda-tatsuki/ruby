# frozen_string_literal: true

# このファイルで学ぶこと:
# - メソッド定義、引数、戻り値、呼び出し記法の基本挙動を確認する。
# なぜ学ぶか:
# - 引数の受け渡しと戻り値の扱いを誤ると、処理分割したコードがすぐ壊れるため。
# このファイルを終えるとできること:
# - 責務ごとにメソッドを分割し、必要な引数を渡して期待どおりの値を返せる。

require_relative "../common/output_helper"
extend LearnOutputHelper

# ------------------------------------------------------------
# 0) Week1-2 / Methods and Calling（メソッド定義と呼び出し）
# ------------------------------------------------------------
section("Week1-2 / Methods and Calling")

# ------------------------------------------------------------
# 1) 公式リンク
# ------------------------------------------------------------
section("公式リンク")
# メソッドの定義と呼び出しの仕様は、この2つの公式ページで網羅されています。
# 迷ったときは、必ずここに戻って正確な定義を確認してください。
doc("https://docs.ruby-lang.org/en/3.3/syntax/methods_rdoc.html")
doc("https://docs.ruby-lang.org/en/3.3/syntax/calling_methods_rdoc.html")

# ------------------------------------------------------------
# 2) メソッド定義と戻り値
# ------------------------------------------------------------
section("メソッド定義と戻り値")
# なぜこれを学ぶのか:
# メソッドは、処理をまとめて再利用するための基本単位です。
# Ruby のメソッドは「最後に評価された式が戻り値になる」という特徴があり、
# return を省略できるため、簡潔なコードを書けます。
#
# Ruby の設計思想:
# Ruby では、メソッドも「式」として扱われ、必ず値を返します。
# return を省略すると、最後に評価された式が自動的に戻り値になります。
# これにより、「値を返す」という意図が明確になり、コードが読みやすくなります。
#
# 用語解説:
# - **def**: メソッドを定義するキーワード
# - **戻り値**: メソッドが返す値（return で明示的に返すか、最後の式が自動的に返る）
# - **引数**: メソッドに渡す値
#
# 何を確認するか:
# - def でメソッドを定義できること
# - return を省略しても、最後の式が戻り値になること
# - return を明示的に書くこともできること
# return を省略した場合、最後に評価された式が戻り値になる
def greet(name)
  "Hello, #{name}"  # この式が戻り値になる
end

# return を明示的に書くこともできる
def greet_with_return(name)
  return "Hi, #{name}"  # return で明示的に値を返す
end

result("greet('Taro')", greet("Taro"))
result("greet_with_return('Hanako')", greet_with_return("Hanako"))
expected("greet('Taro')", "Hello, Taro")

note("return を省略すると、最後の式が自動的に戻り値になります。")
note("return は、メソッドの途中で処理を終了したいときに使います。")

# ------------------------------------------------------------
# 3) 引数: デフォルト / 可変長 / キーワード
# ------------------------------------------------------------
section("引数: デフォルト / 可変長 / キーワード")
# なぜこれを学ぶのか:
# メソッドには、さまざまな形式の引数を渡せます。
# デフォルト引数、可変長引数、キーワード引数を使いこなすと、
# 柔軟で読みやすいメソッドを定義できます。
#
# Ruby の設計思想:
# Ruby では、引数の種類が豊富で、柔軟なメソッド定義が可能です。
# - デフォルト引数: 引数を省略したときの初期値を設定できる
# - 可変長引数 (*args): 任意の個数の引数を配列として受け取る
# - キーワード引数 (key: value): 名前付きで引数を渡せる（可読性が高い）
# - 可変長キーワード引数 (**kwargs): 任意の個数のキーワード引数をハッシュとして受け取る
#
# 用語解説:
# - **デフォルト引数**: 引数を省略したときの初期値（例: `role = "member"`）
# - **可変長引数 (*args)**: 任意の個数の引数を配列として受け取る
# - **キーワード引数 (key: value)**: 名前付きで引数を渡す（順序を気にしなくて良い）
# - **可変長キーワード引数 (**kwargs)**: 任意の個数のキーワード引数をハッシュとして受け取る
#
# 何を確認するか:
# - デフォルト引数を省略できること
# - *args で任意の個数の引数を受け取れること
# - キーワード引数で名前付きで引数を渡せること
# - **kwargs で任意の個数のキーワード引数を受け取れること
# デフォルト引数、キーワード引数、可変長キーワード引数を組み合わせた例
def build_user(name, role = "member", tags: [], active: true, **meta)
  # name: 必須の位置引数
  # role: デフォルト引数（省略すると "member" になる）
  # tags: キーワード引数（省略すると [] になる）
  # active: キーワード引数（省略すると true になる）
  # **meta: 可変長キーワード引数（任意の個数のキーワード引数を受け取る）
  { name: name, role: role, tags: tags, active: active, meta: meta }
end

# 可変長引数の例
def sum_all(*numbers)
  # *numbers: 任意の個数の引数を配列として受け取る
  # reduce(0, :+) は、配列の要素を順番に足し合わせる
  numbers.reduce(0, :+)
end

# 可変長キーワード引数 (**kwargs) の最小例
def collect_options(**kwargs)
  # **kwargs: 渡されたキーワード引数を Hash として受け取る
  kwargs
end

result("build_user('Taro')", build_user("Taro").inspect)
result("build_user('Jiro', 'admin', tags: %w[ruby], team: 'backend')", build_user("Jiro", "admin", tags: %w[ruby], team: "backend").inspect)
result("sum_all(1, 2, 3, 4)", sum_all(1, 2, 3, 4))
result("collect_options()", collect_options().inspect)
result("collect_options(timeout: 30)", collect_options(timeout: 30).inspect)
result("collect_options(timeout: 30, retries: 2, dry_run: true)", collect_options(timeout: 30, retries: 2, dry_run: true).inspect)
expected("sum_all(1, 2, 3, 4)", "10")
expected("collect_options()", "{}")
expected("collect_options(timeout: 30)", "{:timeout=>30}")

note("キーワード引数は、引数の意味が明確になるため、可読性が高いです。")
note("**kwargs は、任意の個数のキーワード引数を受け取るときに便利です。")

# ------------------------------------------------------------
# 4) メソッド呼び出し: レシーバと public_send
# ------------------------------------------------------------
section("メソッド呼び出し: レシーバと public_send")
# なぜこれを学ぶのか:
# Ruby では、メソッドは「レシーバ」（オブジェクト）に対して呼び出されます。
# また、public_send を使うと、メソッド名を動的に指定して呼び出せます。
#
# Ruby の設計思想:
# Ruby は「すべてがオブジェクト」という設計思想を持ち、
# メソッドは必ずオブジェクト（レシーバ）に対して呼び出されます。
# public_send は、メソッド名を動的に指定できるため、
# メタプログラミングやリフレクションで活用されます。
#
# 用語解説:
# - **レシーバ**: メソッドを呼び出す対象のオブジェクト（例: "ruby".upcase の "ruby"）
# - **public_send**: メソッド名を動的に指定して呼び出すメソッド
# - **シンボル (:method_name)**: メソッド名を表す軽量な識別子
#
# 何を確認するか:
# - メソッドはレシーバに対して呼び出されること
# - public_send でメソッド名を動的に指定できること
text = "ruby"

# 通常のメソッド呼び出し（レシーバは text）
result("text.upcase", text.upcase)
expected("text.upcase", "RUBY")

# public_send でメソッド名を動的に指定
method_name = :reverse  # シンボルでメソッド名を指定
result("text.public_send(method_name)", text.public_send(method_name))

note("public_send は、メソッド名を動的に指定できるため、柔軟なコードを書けます。")
note("ただし、public メソッドのみ呼び出せます（private メソッドは呼び出せない）。") 

# ------------------------------------------------------------
# 5) 理解チェック（3問）
# ------------------------------------------------------------
section("理解チェック (3問)")
# このセクションでは、メソッド定義と呼び出しの理解度を確認します。
# 答えを見る前に、まず自分で考えてみてください。

puts "Q1. `def` で定義したメソッドの戻り値は、`return` を省略した場合どう決まるか。"
puts "Q2. `*args` と `**kwargs` の役割を答えよ。"
puts "Q3. `public_send(:upcase)` と `upcase` の関係を説明せよ。"
puts ""
puts "【解答例】"
puts "A1. 最後に評価された式が戻り値になる。"
puts "A2. `*args` は可変長の位置引数、`**kwargs` は可変長のキーワード引数を受け取る。"
puts "A3. どちらも同じ public メソッド呼び出しで、`public_send` はメソッド名を動的に指定できる。"

puts "\n完了: メソッド定義と呼び出しの基本を確認しました。"
puts "次のステップ: 演算子と優先順位（03_operators_and_precedence.rb）に進んでください。"
