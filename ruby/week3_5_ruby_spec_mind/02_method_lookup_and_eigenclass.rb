# frozen_string_literal: true

# このファイルで学ぶこと:
# - メソッド探索順と特異クラス（eigenclass）の実体を確認する。
# なぜ学ぶか:
# - include/prepend/特異メソッドが混在すると探索順を誤認しやすいため。
# このファイルを終えるとできること:
# - メソッドがどこで解決されたかを ancestors と singleton_class から追跡できる。

require_relative "../common/output_helper"
extend LearnOutputHelper

# このファイル全体のテーマ: メソッド探索順と特異クラスの実体を観測して理解する。

# ------------------------------------------------------------
# 0) Week3-5 / Method Lookup and Eigenclass
# ------------------------------------------------------------
section("Week3-5 / Method Lookup and Eigenclass")

# ------------------------------------------------------------
# 1) 公式リンク
# ------------------------------------------------------------
# 仕様参照先を固定し、探索順で迷ったときに一次情報へ戻るセクション。
section("公式リンク")
# 探索順は calling_methods_rdoc の Method Lookup 節に定義される。
# 迷ったときは、必ずここに戻って正確な定義を確認してください。
# 特に prepend/include の違い、特異クラスの仕組みは Ruby の核心です。
doc("https://docs.ruby-lang.org/en/3.3/syntax/calling_methods_rdoc.html")
doc("https://docs.ruby-lang.org/en/3.3/Module.html")

module AuditTrail
  # 用語解説:
  # - **super**: 次の探索先（親クラスやモジュール）の同名メソッドを呼び出すキーワード
  # - **委譲**: 処理を別のメソッドに任せること
  
  # Hero.new.attack 呼び出し時、prepend によりこのメソッドが最初に選ばれる。
  def attack
    # super で次の探索先（この場合は Skill#attack）を呼び出し、
    # その結果を "audit(...)" で包む
    "audit(#{super})"
  end
end

module Skill
  def attack
    "skill"
  end
end

class Character
  def attack
    "base"
  end
end

class Hero < Character
  # 用語解説:
  # - **include**: モジュールをクラスの「後ろ」に挿入（クラス本体の後に探索される）
  # - **prepend**: モジュールをクラスの「前」に挿入（クラス本体より先に探索される）
  
  include Skill       # Skill を後ろに挿入（クラス本体より後で探索）
  prepend AuditTrail  # AuditTrail を前に挿入（クラス本体より先で探索）
end

# prepend/include/superclass を含む探索経路を実データで確認するセクション。

# ------------------------------------------------------------
# 2) 探索順の確認
# ------------------------------------------------------------
section("探索順の確認")
# 用語解説:
# - **多態性（ポリモーフィズム）**: 同じメソッド名でも、オブジェクトによって異なる動作をすること
# - **ancestors（祖先）**: メソッド探索の経路（どのクラス・モジュールを順番に探すか）
#
# なぜこれを学ぶのか:
# Ruby では、メソッドが呼ばれたとき「どのメソッド定義が選ばれるか」が重要です。
# prepend、include、継承（superclass）の順序を理解することで、
# 複雑な動的拡張でも挙動を予測できるようになります。
#
# 何を確認するか:
# - ancestors メソッドで、メソッド探索の順序を確認できること
# - prepend が最優先で探索されること
# - ancestors の配列順が、そのままメソッド探索の順序になること
#
# どう確認するか:
# `Hero.ancestors` を表示し、その後 `Hero.new.attack` を実行して
# `AuditTrail#attack -> super -> Skill#attack` の連鎖結果になるか確認する。
# ancestors: メソッド探索の順序を配列で返す
# 配列の先頭から順番に探索される
result("Hero.ancestors", Hero.ancestors.inspect)

# Hero.new.attack の探索の流れ:
# 1. AuditTrail#attack が見つかる（prepend で最優先）
# 2. AuditTrail#attack 内で super を呼ぶ
# 3. 次の探索先 Skill#attack が見つかる
# 4. Skill#attack が "skill" を返す
# 5. AuditTrail#attack が "audit(skill)" を返す
result("Hero.new.attack", Hero.new.attack)

expected("探索順", "prepend -> class -> include -> superclass")
expected("Hero.new.attack", "audit(skill)")

# 特異クラスに定義されたメソッドの所有者（owner）を確認するセクション。

# ------------------------------------------------------------
# 3) 特異クラス（singleton class）
# ------------------------------------------------------------
section("特異クラス（singleton class）")
hero = Hero.new

# 用語解説:
# - **特異クラス（singleton class / eigenclass）**: 特定のオブジェクト1つだけのためのクラス
# - **owner**: メソッドが定義されているクラスやモジュール
# - **テストダブル**: テスト用の代替オブジェクト
#
# なぜこれを学ぶのか:
# Ruby では、特定のオブジェクト1つだけに機能を追加できます。
# これにより、クラス全体を変更せずに、一時的な拡張やテスト用の振る舞いを実現できます。
#
# 何を確認するか:
# - `roar` メソッドが Hero クラスではなく、hero オブジェクトの特異クラスに定義されること
# - このメソッドは hero という1つのオブジェクトだけで使えること
#
# どう確認するか:
# `hero.method(:roar).owner` と `hero.singleton_class` を比較し、
# owner が一致するかを真偽値で確認する。

# 特異メソッドの定義: def オブジェクト名.メソッド名
def hero.roar
  "roar"
end

result("hero.roar", hero.roar)

# ancestors の最初の要素が、hero の特異クラス自身であることを確認
result("hero.singleton_class.ancestors.first == hero.singleton_class", hero.singleton_class.ancestors.first == hero.singleton_class)

# roar メソッドの owner（定義場所）が、hero の特異クラスであることを確認
result("hero.method(:roar).owner == hero.singleton_class", hero.method(:roar).owner == hero.singleton_class)

# `class << self` が「クラスメソッド=特異メソッド」を表現することを確認するセクション。

# ------------------------------------------------------------
# 4) class << self
# ------------------------------------------------------------
section("class << self")
# 用語解説:
# - **クラスメソッド**: クラス自体に対して呼び出すメソッド（例: Wizard.category）
# - **class << self**: クラスの特異クラスを開いて、その中でメソッドを定義する構文
#
# なぜこれを学ぶのか:
# Ruby では、クラスメソッドも実は「クラスオブジェクトの特異メソッド」です。
# `class << self` は、この事実を明示的に表現する構文です。
#
# クラスメソッドの定義方法は3つあります:
# 1. `def self.category` （最も一般的）
# 2. `def Wizard.category` （クラス名を直接指定）
# 3. `class << self` の中で定義 （複数のクラスメソッドをまとめて定義するときに便利）
#
# 何を確認するか:
# - `Wizard.category` が呼べること
# - `category` の定義先が Wizard の特異クラスであること
#
# どう確認するか:
# `Wizard.category` の結果文字列と、
# `Wizard.singleton_class.instance_methods(false)` の包含判定を出力して確認する。

class Wizard
  # class << self: Wizard クラスの特異クラスを開く
  # この中で定義したメソッドは、クラスメソッドになる
  class << self
    def category
      "magic-user"
    end
  end
end

# Wizard.category はクラスメソッドとして呼び出せる
result("Wizard.category", Wizard.category)

# category メソッドが Wizard の特異クラスに定義されていることを確認
result("Wizard.singleton_class.instance_methods(false).include?(:category)", Wizard.singleton_class.instance_methods(false).include?(:category))

# 3問で探索順・owner・super の因果関係を説明できるか確認するセクション。

# ------------------------------------------------------------
# 5) 理解チェック (3問)
# ------------------------------------------------------------
section("理解チェック (3問)")
# 用語解説:
# - **理解チェック**: 学んだ探索規則を、最小コードで再現できるか確認する手順
#
# なぜこれを学ぶのか:
# prepend/include/super は組み合わせで挙動が変わるため、再現可能な理解が必要。
#
# 何を確認するか:
# - ancestors の順序
# - 特異メソッドの owner
# - super 削除時の連鎖切断
#
# どう確認するか:
# 3問とも、答えを `irb` で実行してから解答例と比較する。

puts "Q1. `prepend` と `include` を同時に使ったとき、`ancestors` の順序を答えよ。"
puts "Q2. 特異メソッド `hero.roar` の owner を確認する1行コードを書け。"
puts "Q3. `super` を削除すると `Hero.new.attack` はどう変わるか答えよ。"
puts ""
puts "【解答例】"
puts "A1. 例: `Hero.ancestors #=> [AuditTrail, Hero, Skill, Character, Object, Kernel, BasicObject]`"
puts "A2. `hero.method(:roar).owner == hero.singleton_class`"
puts "A3. `super` で次の探索先へ委譲しなくなるため、`Skill#attack` まで届かず結果が変わる（連鎖が切れる）。"

puts "\n完了: method lookup と特異クラスの挙動を確認しました。"
puts "次のステップ: method_missing とメタプログラミング（03_method_missing_and_metaprogramming.rb）に進んでください。"
