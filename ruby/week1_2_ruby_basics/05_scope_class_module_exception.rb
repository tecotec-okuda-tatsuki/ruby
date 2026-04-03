# frozen_string_literal: true

# このファイルで学ぶこと:
# - 変数スコープ、Class/Module、例外処理の基礎挙動を確認する。
# なぜ学ぶか:
# - スコープ漏れや例外未処理は本番障害の原因になりやすく、初期段階で境界を理解する必要があるため。
# このファイルを終えるとできること:
# - 適切なスコープで状態を保持し、例外を補足して異常系の挙動を制御できる。

require_relative "../common/output_helper"
extend LearnOutputHelper

# ------------------------------------------------------------
# 0) Week1-2 / Scope, Class/Module, Exception
# ------------------------------------------------------------
section("Week1-2 / Scope, Class/Module, Exception")

# ------------------------------------------------------------
# 1) 公式リンク
# ------------------------------------------------------------
section("公式リンク")
# 構文の根拠は syntax ページ、メソッド探索は Module ページで確認する。
# 迷ったときは、必ずここに戻って正確な定義を確認してください。
# 特に Module のページは、include/prepend/extend の違いが詳しく書かれています。
doc("https://docs.ruby-lang.org/en/3.3/syntax/modules_and_classes_rdoc.html")
doc("https://docs.ruby-lang.org/en/3.3/Module.html")
doc("https://docs.ruby-lang.org/en/3.3/syntax/exceptions_rdoc.html")
doc("https://docs.ruby-lang.org/ja/3.3/doc/spec=2fdef.html")

GLOBAL_NAME = "RubyLearner"

module Greeting
  # 用語解説:
  # - **module（モジュール）**: 複数のクラスで共有できる機能のまとまり
  # - **mix-in（ミックスイン）**: モジュールをクラスに取り込んで機能を追加すること
  # - **composition（合成）**: 継承ではなく、機能を組み合わせて作る設計手法
  #
  # なぜモジュールを使うのか:
  # 継承（親クラスから子クラスへ）だけでなく、モジュールで機能を分離することで、
  # 複数のクラスで同じ機能を再利用できます。これが mix-in（ミックスイン）です。
  # Ruby では「継承よりも合成」を重視する設計思想があります。
  #
  # 補足: @name について
  # `@name` はインスタンス変数（オブジェクトごとに異なる値を持つ変数）です。
  # この変数は、後で定義する User クラスの initialize メソッドで設定されます。
  def greet
    "Hello, #{@name}!"  # #{...} は文字列内に変数を埋め込む記法（式展開）
  end
end

class User
  # include で Greeting モジュールのインスタンスメソッドを取り込む
  # これにより、User のインスタンスで greet メソッドが使えるようになる
  include Greeting

  # 用語解説:
  # - **クラス変数（@@変数名）**: クラス全体で共有される変数（すべてのインスタンスで同じ値）
  # - **インスタンス変数（@変数名）**: インスタンスごとに異なる値を持つ変数
  # - **クラスメソッド（self.メソッド名）**: インスタンスではなくクラス自体に対して呼び出すメソッド
  @@count = 0  # クラス変数: User が何個作られたかをカウント

  def initialize(name)
    # initialize は「コンストラクタ」と呼ばれ、インスタンス作成時に自動的に呼ばれる
    @name = name  # インスタンス変数: このインスタンス固有の名前を保存
    @@count += 1  # クラス変数: User が作られるたびに1増える
  end

  def self.count
    # クラスメソッド: User.count のように、クラスに対して呼び出す
    # 現在までに作られた User の数を返す
    @@count
  end
end

# ------------------------------------------------------------
# 2) module + include
# ------------------------------------------------------------
section("module + include")
# 何を確認するか:
# - include した Greeting モジュールのメソッド（greet）が、User インスタンスで呼べること
# - クラス変数（@@count）が、インスタンスを作るたびに増えること
# - 定数（GLOBAL_NAME）が参照できること
#
# どう確認するか:
# User インスタンスを2つ作り、greet メソッドと User.count の結果を確認します。
user1 = User.new("Taro")
user2 = User.new("Hanako")
result("user1.greet", user1.greet)
result("user2.greet", user2.greet)
result("User.count", User.count)
result("GLOBAL_NAME", GLOBAL_NAME)
expected("User.count", "2")

# ------------------------------------------------------------
# 3) ブロックスコープ
# ------------------------------------------------------------
section("ブロックスコープ")
# 用語解説:
# - **スコープ（scope）**: 変数が有効な範囲
# - **ブロックローカル変数**: ブロック内でのみ有効な変数
#
# なぜこれを学ぶのか:
# 変数が使える範囲（スコープ）を狭く保つことで、
# 意図しない変数の上書きや混同によるバグを防げます。
# Ruby のブロックローカル変数は、そのための安全装置です。
#
# 何を確認するか:
# ブロック内で作った変数（inner）が、ブロックの外では使えないこと。
outer = "outer"  # ブロックの外で定義した変数

3.times do |i|
  # ブロック内で定義した変数 inner は、ブロック内でのみ有効
  inner = "inner-#{i}"
  # outer はブロックの外で定義されているので、ブロック内でも使える
  puts "outer と inner の可視範囲: #{outer} / #{inner}"
end

# ブロックを抜けた後、inner は未定義になる
# `defined?` は変数が定義されているかを調べるメソッド（未定義なら nil を返す）
result("defined?(inner)", defined?(inner).inspect)
expected("defined?(inner)", "nil")

# ------------------------------------------------------------
# 4) クラス変数の共有挙動
# ------------------------------------------------------------
section("クラス変数の共有挙動")
# なぜこれを学ぶのか:
# クラス変数（@@変数名）は、親クラスと子クラスで共有されます。
# これは便利な場合もありますが、意図しない副作用を生むこともあります。
# そのため、実務では「クラスインスタンス変数」（@変数名をクラスメソッド内で使う）を
# 選ぶことも多いです。
#
# 何を確認するか:
# 親クラス（ParentCounter）と子クラス（ChildCounter）で、
# クラス変数（@@counter）が共有されることを確認します。
# つまり、どちらから更新しても同じカウンタが増えます。
class ParentCounter
  @@counter = 0  # クラス変数: 継承チェーン全体で共有される

  # クラスメソッド定義パターン1:
  # `def self.メソッド名` は、クラスオブジェクト（ParentCounter）に
  # 直接メソッドを定義する書き方。
  def self.inc
    @@counter += 1  # カウンタを1増やす
  end

  def self.counter
    @@counter  # 現在のカウンタ値を返す
  end
end

# 補足: 「self. なし」でもインスタンス化不要メソッドを定義できる。
# `class << self` の中では、受け手がすでにクラス自身なので
# `def ping` のように self を省略して書ける。
class StaticMethodStyleDemo
  class << self
    def ping
      "pong"
    end
  end
end

result("StaticMethodStyleDemo.ping", StaticMethodStyleDemo.ping)
expected("StaticMethodStyleDemo.ping", "pong")
note("`def self.ping` と `class << self; def ping; end; end` はどちらも StaticMethodStyleDemo.ping で呼べる")

class ChildCounter < ParentCounter
  # ParentCounter を継承しているので、@@counter を共有する
end

# ParentCounter と ChildCounter で同じカウンタを操作
ParentCounter.inc  # @@counter が 0 → 1
ChildCounter.inc   # @@counter が 1 → 2（同じカウンタが増える）

result("ParentCounter.counter", ParentCounter.counter)  # 2
result("ChildCounter.counter", ChildCounter.counter)    # 2（同じ値）

expected("両方同じ値", "2")
note("クラス変数（@@）は親子で共有されるため、実務では「クラスインスタンス変数」（@counter）を使うことが多い")

# ------------------------------------------------------------
# 5) def 仕様: デフォルト引数と評価順
# ------------------------------------------------------------
section("def 仕様: デフォルト引数と評価順")
# 1次情報:
# - https://docs.ruby-lang.org/ja/3.3/doc/spec=2fdef.html
#   (メソッド定義, メソッドの評価)
#
# 何を確認するか:
# - デフォルト引数式は「定義時」ではなく「呼び出し時」に評価される
# - rescue/else/ensure が def 本体に直接書ける
#   - rescue: 例外が発生したときだけ実行
#   - else: 例外が発生しなかったときだけ実行
#   - ensure: 例外の有無に関係なく最後に必ず実行
$default_arg_source = 3

def default_arg_demo(x, y = $default_arg_source)
  10 * x + y
end

$default_arg_source = 7
result("default_arg_demo(5)", default_arg_demo(5))
expected("default_arg_demo(5)", "57")

def eval_order_demo(mode)
  # mode が :error のときだけ、意図的に例外を発生させる
  raise "intentional error" if mode == :error

  # 例外が起きなければ、この戻り値は else で上書きされる
  "start-#{mode}"
rescue StandardError => e
  # rescue は「例外が起きたときだけ」実行される
  "rescued: #{e.class}"
else
  # else は「例外が一度も起きなかったときだけ」実行される
  "else-ran"
ensure
  # ensure は「例外の有無に関係なく」必ず最後に実行される
  puts "eval_order_demo ensure ran (mode=#{mode})"
end

result("eval_order_demo(:ok)", eval_order_demo(:ok).inspect)
expected("eval_order_demo(:ok)", "\"else-ran\"")
result("eval_order_demo(:error)", eval_order_demo(:error).inspect)
expected("eval_order_demo(:error)", "\"rescued: RuntimeError\"")

# ------------------------------------------------------------
# 6) def 仕様: 特異メソッド / クラスメソッド / 可視性
# ------------------------------------------------------------
section("def 仕様: 特異メソッド / クラスメソッド / 可視性")
# 1次情報:
# - https://docs.ruby-lang.org/ja/3.3/doc/spec=2fdef.html
#   (特異メソッド定義, クラスメソッドの定義, 呼び出し制限)
#
# 用語解説:
# - **特異メソッド（singleton method）**: 1つのオブジェクトだけに定義されるメソッド
# - **クラスメソッド**: クラスオブジェクトに定義されるメソッド（`def self.xxx`）
# - **可視性（visibility）**: `public / protected / private` で呼び出し可能範囲を制御する仕組み
#
# なぜこれを学ぶのか:
# オブジェクト単位の拡張（特異メソッド）とクラス単位のAPI（クラスメソッド）を分けると、
# どこで何を呼べるかをコード上で固定できる。さらに可視性を使うと、
# 外部公開するメソッドと内部専用メソッドを明確に分離できる。
#
# 何を確認するか:
# - 特異メソッド `only_here` は定義したオブジェクトだけが持つこと
# - `clone` は特異メソッドを引き継ぐが、`dup` は引き継がないこと
# - 子クラスから親クラスのクラスメソッドを呼べること
# - `private` と `protected` の呼び出し条件が異なること
#
# どう確認するか:
# `result` / `expected` の出力で、4項目が期待値どおりかを順番に確認する。

obj = Object.new
# `obj` だけが持つ特異メソッド。別の Object.new には生えない。
def obj.only_here
  "singleton"
end
result("obj.only_here", obj.only_here)
expected("obj.only_here", "singleton")

clone_obj = obj.clone
dup_obj = obj.dup
# respond_to?(:メソッド名) は「そのオブジェクトでそのメソッドを呼べるか」を true/false で返す。
# ここでは only_here（特異メソッド）を clone/dup 後のオブジェクトが持っているかを確認している。
result("clone_obj.respond_to?(:only_here)", clone_obj.respond_to?(:only_here))
result("dup_obj.respond_to?(:only_here)", dup_obj.respond_to?(:only_here))
expected("clone は特異メソッドを引き継ぐ", "true")
expected("dup は特異メソッドを引き継がない", "false")

class BaseClassMethodDemo
  def self.tag
    "base-tag"
  end
end

class ChildClassMethodDemo < BaseClassMethodDemo
end

result("ChildClassMethodDemo.tag", ChildClassMethodDemo.tag)
expected("ChildClassMethodDemo.tag", "base-tag")

class VisibilityDemo
  # reveal(other) は可視性の差を1回で確認するメソッド。
  # 引数 other は「自分(self)とは別の VisibilityDemo インスタンス」を受け取る。
  # この other を使うことで、protected は「同系オブジェクト経由で呼べる」ことを検証できる。
  # 返り値は下の配列リテラル `[ ... ]`。
  # `[式1, 式2, 式3]` は、各式を左から評価して1つの配列にまとめる構文。
  # Ruby はメソッド末尾の式を戻り値にするため、reveal はこの配列を返す。
  def reveal(other)
    [
      private_token,          # private: 関数形式なら呼べる
      self.protected_token,   # protected: self 経由で呼べる
      other.protected_token   # protected: 同じクラスの別インスタンス経由でも呼べる
    ]
  end

  def explicit_private_call
    self.private_token
  end

  # protected:
  # この行より下で定義するメソッドは protected 扱いになる（次の可視性指定まで有効）。
  # protected メソッドは、同じクラス/サブクラスのインスタンス同士なら呼び出せる。
  protected

  def protected_token
    "protected-ok"
  end

  private

  def private_token
    "private-ok"
  end
end

v1 = VisibilityDemo.new
v2 = VisibilityDemo.new
# v1 が呼び出し側（self）、v2 が reveal の引数 other。
# `other.protected_token` が成功することで、protected の呼び出し条件を確認できる。
result("v1.reveal(v2)", v1.reveal(v2).inspect)
expected("v1.reveal(v2)", "[\"private-ok\", \"protected-ok\", \"protected-ok\"]")

result("v1.explicit_private_call", v1.explicit_private_call)
expected("v1.explicit_private_call", "private-ok")

# ------------------------------------------------------------
# 7) def 仕様: alias / undef / defined?
# ------------------------------------------------------------
section("def 仕様: alias / undef / defined?")
# 1次情報:
# - https://docs.ruby-lang.org/ja/3.3/doc/spec=2fdef.html
#   (alias, undef, defined?)
#
# 用語解説:
# - **alias**: 既存メソッドに別名を付ける構文
# - **remove_method**: そのクラス自身に定義されたメソッドだけを削除する
# - **undef**: そのクラスで「そのメソッド名を呼び出し禁止」にする
# - **defined?**: 式が現在の文脈で有効かを文字列または nil で返す演算子
#
# なぜこれを学ぶのか:
# リファクタや互換対応でメソッド名を置き換えるとき、
# 「別名保存」「削除」「呼び出し禁止」を区別できないと意図しない呼び出しが残る。
# `defined?` を使うと、実行前にその式が成立するかを機械的に確認できる。
#
# 何を確認するか:
# - `alias old_greet greet` により旧実装を保持したまま新実装で再利用できること
# - `remove_method` は親クラス探索に戻ること
# - `undef` は親クラスに同名メソッドがあっても呼べないこと
# - `defined?(...)` が `"method"` または `nil` を返し、差を判定できること
#
# どう確認するか:
# `AliasDemo`, `ChildRemove`, `ChildUndef`, `SuperDefinedChild` の4ケースを
# `result` / `expected` で比較して挙動差を確認する。

class AliasDemo
  def greet
    "hello"
  end

  alias old_greet greet

  def greet
    "#{old_greet}-v2"
  end
end

result("AliasDemo.new.greet", AliasDemo.new.greet)
expected("AliasDemo.new.greet", "hello-v2")

class ParentRemoveVsUndef
  def ping
    "parent-ping"
  end
end

class ChildRemove < ParentRemoveVsUndef
  def ping
    "child-ping"
  end
  remove_method :ping
end

class ChildUndef < ParentRemoveVsUndef
  undef :ping
end

result("ChildRemove.new.ping", ChildRemove.new.ping)
expected("ChildRemove.new.ping", "parent-ping")

begin
  ChildUndef.new.ping
rescue NameError => e
  result("ChildUndef.new.ping raises", e.class)
end
expected("ChildUndef.new.ping raises", "NoMethodError")

result("defined?(ChildRemove.new.ping)", defined?(ChildRemove.new.ping).inspect)
result("defined?(ChildUndef.new.ping)", defined?(ChildUndef.new.ping).inspect)
expected("defined?(ChildRemove.new.ping)", "\"method\"")
expected("defined?(ChildUndef.new.ping)", "nil")

class SuperDefinedBase
  def token
    :base
  end
end

class SuperDefinedChild < SuperDefinedBase
  # `[defined?(super), super]` は2つの値を配列で返す:
  # 1要素目: `defined?(super)` -> この場所で super 呼び出しが成立するなら "super"、成立しないなら nil
  # 2要素目: `super` -> 親クラス（SuperDefinedBase#token）を実行した戻り値
  # このクラスでは親に token があるため、結果は ["super", :base] になる。
  def token
    [defined?(super), super]
  end
end

result("SuperDefinedChild.new.token", SuperDefinedChild.new.token.inspect)
expected("SuperDefinedChild.new.token", "[\"super\", :base]")

# ------------------------------------------------------------
# 8) def 仕様: トップレベル def の所属（main / Object / private）
# ------------------------------------------------------------
section("def 仕様: トップレベル def の所属（main / Object / private）")
# 1次情報:
# - https://docs.ruby-lang.org/ja/3.3/doc/spec=2fdef.html
#   (トップレベルでのメソッド定義)
# - https://docs.ruby-lang.org/en/3.3/Object.html
#
# 用語解説:
# - **トップレベル**: class/module の外側にある最外層の実行コンテキスト
# - **main**: トップレベルでの `self` として使われる特別なオブジェクト
#
# なぜこれを学ぶのか:
# class の外に書いた `def` が「どこに所属するか」を固定で説明できるようにするため。
# この所属を知らないと、メソッド汚染や可視性エラーの原因を追えない。
#
# 何を確認するか:
# - トップレベルの `self` が main（class は Object）であること
# - トップレベル `def` が Object の private instance method として定義されること
# - 直接呼び出しは成功し、`self.` を付けた呼び出しは NoMethodError になること
#
# どう確認するか:
# `lonely_method` をトップレベルで定義し、owner/可視性/呼び出し結果を順に比較する。
result("self", self)
result("self.class", self.class)

def lonely_method
  "I belong to Object as private"
end

result("method(:lonely_method).owner", method(:lonely_method).owner)
result("Object.private_instance_methods.include?(:lonely_method)", Object.private_instance_methods.include?(:lonely_method))
result("private_methods.include?(:lonely_method)", private_methods.include?(:lonely_method))
result("lonely_method", lonely_method)

begin
  self.lonely_method
rescue NoMethodError => e
  result("self.lonely_method", e.class)
end

expected("self.class", "Object")
expected("method(:lonely_method).owner", "Object")
expected("Object.private_instance_methods.include?(:lonely_method)", "true")
expected("private_methods.include?(:lonely_method)", "true")
expected("self.lonely_method", "NoMethodError")

# ------------------------------------------------------------
# 9) 例外処理 begin-rescue-ensure
# ------------------------------------------------------------
section("例外処理 begin-rescue-ensure")
# 用語解説:
# - **例外（exception）**: プログラム実行中に発生するエラー
# - **begin-rescue**: 例外が発生する可能性のあるコードを安全に実行する仕組み
# - **ensure**: 例外の有無に関わらず、必ず実行される処理
#
# なぜこれを学ぶのか:
# プログラムでは、予期しないエラー（例: 0で割る、ファイルが見つからない）が発生します。
# 例外処理を使うことで、エラーが起きても適切に対処し、プログラムを安全に動かせます。
#
# 例外処理の構造:
# - **begin**: 例外が発生するかもしれない処理を書く
# - **rescue**: 例外が発生したときの処理を書く
# - **ensure**: 成功・失敗に関わらず、必ず実行される処理（ファイルを閉じる、など）
#
# 何を確認するか:
# - 0で割ろうとすると ZeroDivisionError という例外が発生すること
# - rescue で例外を捕まえて、戻り値を nil にできること
# - ensure は、例外の有無に関わらず必ず実行されること
#
# どう確認するか:
# `safe_div(10, 2)` と `safe_div(10, 0)` を連続実行し、
# 戻り値（5 / nil）と `ensure` の出力が両方のケースで出ることを確認する。
def safe_div(a, b)
  value = nil
  begin
    # 通常の処理: a を b で割る
    value = a / b
  rescue ZeroDivisionError => e
    # 例外が発生したときの処理
    # `=> e` で例外オブジェクトを変数 e に代入
    puts "0除算エラー: #{e.class} / #{e.message}"
    value = nil  # エラー時は nil を返すようにする
  ensure
    # 成功・失敗に関わらず、必ず実行される処理
    puts "safe_div finished (a=#{a}, b=#{b})"
  end
  value  # 最終的な戻り値
end

# 正常なケース: 10 ÷ 2 = 5
result("safe_div(10, 2)", safe_div(10, 2).inspect)

# 異常なケース: 10 ÷ 0 → ZeroDivisionError が発生 → rescue で nil を返す
result("safe_div(10, 0)", safe_div(10, 0).inspect)

expected("safe_div(10, 0)", "nil")

# ------------------------------------------------------------
# 10) 理解チェック（3問）
# ------------------------------------------------------------
section("理解チェック (3問)")
# 用語解説:
# - **理解チェック**: 学んだ仕様を「説明できる」だけでなく「再現できる」状態か確認する手順
# - **再現**: 同じコードを実行して同じ出力を得ること
#
# なぜこれを学ぶのか:
# Ruby の仕様は「読んで理解したつもり」になりやすいため、
# 最後に実行ベースで確認して知識を固定する。
#
# 何を確認するか:
# - デフォルト引数の評価タイミング（定義時ではなく呼び出し時）
# - `remove_method` と `undef` の差
# - `private` / `protected` の呼び出し条件
#
# どう確認するか:
# 3問とも、まず自分の答えを `irb` で実行し、その後に下の解答例を実行して差分を確認する。

puts "Q1. デフォルト引数の式が『定義時』ではなく『呼び出し時』に評価されることを1行で示せ。"
puts "Q2. `remove_method` と `undef` の差を、親クラスの同名メソッド有無で示せ。"
puts "Q3. private/protected の呼び出し条件を `self` と `other` の2パターンで示せ。"
puts ""
puts "【解答例】"
puts "A1. 例: `$g=1; def f(x=$g) x end; $g=9; f #=> 9`"
puts "A2. 例: `class P; def m;:p end end; class C<P; def m;:c end; remove_method :m end; class D<P; undef :m end; [C.new.m, (D.new.m rescue $!.class)] #=> [:p, NoMethodError]`"
puts "A3. 例: `private` は関数形式で呼べる。Ruby 3.3 では `self.private_method` でも呼べる。`protected` は同系オブジェクト間(`other.protected_method`)で呼べる。"

puts "\n完了: スコープ・mix-in・def 仕様・例外処理の挙動を確認しました。"
puts "次のステップ: デバッグ出力とTips（06_debugging_output_and_tips.rb）に進んでください。"
