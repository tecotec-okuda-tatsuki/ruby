# frozen_string_literal: true

# このファイルで学ぶこと:
# - オープンクラス/モンキーパッチと Refinements の違いを確認する。
# なぜ学ぶか:
# - 全体影響するパッチは副作用が大きく、適用範囲の制御方法を知る必要があるため。
# このファイルを終えるとできること:
# - グローバル拡張と局所拡張を使い分け、副作用を限定した拡張を選択できる。

require_relative "../common/output_helper"
extend LearnOutputHelper

# このファイル全体のテーマ: オープンクラス拡張の力と副作用、Refinements の局所化を比較する。

# ------------------------------------------------------------
# 0) Week3-5 / Open Class, Monkey Patch, Refinements
# ------------------------------------------------------------
section("Week3-5 / Open Class, Monkey Patch, Refinements")

# ------------------------------------------------------------
# 1) 公式リンク
# ------------------------------------------------------------
# 仕様参照先を固定し、open class/refine/using の定義へ戻るセクション。
section("公式リンク")
# クラス再オープンと refinements の仕様を先に確認してから実行する。
# 迷ったときは、必ずここに戻って正確な定義を確認してください。
# Refinements は、モンキーパッチの副作用を抑える安全な拡張方法です。
#「拡張はするんだけど，その拡張はあるスコープ内でのみ効く。スコープ外では元のまま」を実現する仕組み
doc("https://docs.ruby-lang.org/en/3.3/syntax/modules_and_classes_rdoc.html")
doc("https://docs.ruby-lang.org/en/3.3/syntax/refinements_rdoc.html")
doc("https://guides.rubyonrails.org/active_support_core_extensions.html")

# open class（再オープン）で既存クラスへ後からメソッド追加できることを確認するセクション。

# ------------------------------------------------------------
# 2) オープンクラス
# ------------------------------------------------------------
section("オープンクラス")
# 用語解説:
# - **オープンクラス（open class）**: 既存クラスを再オープンして定義を追加・変更できる仕組み
#   - 対象は自作クラスだけでなく、標準クラス（String/Array など）も含む
#
# なぜこれを学ぶのか:
# Ruby はクラスを「定義して終わり」ではなく、あとから再オープンして拡張できる。
# フレームワークが段階的に機能追加できる柔軟性の源泉。
#
# 何を確認するか:
# 同じ User クラスを再オープンしても、既存インスタンス化フローと共存できること。
#
# どう確認するか:
# `initialize` を最初に定義した後で `greet` を追加し、`User.new("Taro").greet` が成功するか確認する。
# 同じ class User を再度開いてメソッドを追加できる。
class User
  def initialize(name)
    @name = name
  end
end

class User
  def greet
    "Hello, #{@name}"
  end
end

user = User.new("Taro")
result("user.greet", user.greet)

# 標準クラスも同じように再オープンできる。
# 例: 既存の String へ後から独自メソッドを追加する。
class String
  def otsukare
    "#{self}、お疲れ様です！"
  end
end

result('"田中さん".otsukare', "田中さん".otsukare)
note("オープンクラスは定義を分散して書けるが、影響範囲はプロセス全体へ広がる")

# monkey patch がプロセス全体に波及することを確認するセクション。

# ------------------------------------------------------------
# 3) モンキーパッチ（全体影響）
# ------------------------------------------------------------
section("モンキーパッチ（全体影響）")
# 用語解説:
# - **モンキーパッチ（monkey patch）**: 既存クラス/モジュールへ外部から挙動を追加・変更すること
# モンキーパッチ: 「適当にいじくり回す」というニュアンス
#
# なぜこれを学ぶのか:
# 便利だがグローバル副作用が大きく、ライブラリ間衝突の温床になる。
# そのため本番コードでは適用範囲を慎重に管理する必要がある。
# 背景:
# - 複数ライブラリが同じメソッド名を再定義すると「後から読み込まれた定義」が有効になる。
# - 標準メソッドを書き換えると、別機能まで連鎖的に壊れる可能性がある。
#
# 何を確認するか:
# String への追加メソッドがその場の全 String に効くこと。
# 同名メソッド衝突で、読込順によって挙動が変わること。
#
# どう確認するか:
# `class String` を再オープンして `shout` を追加し、任意の文字列リテラルで呼べるか確認する。
# `Array#team_tag` を2回定義し、後勝ちで結果が変わることを確認する。
# String を reopen すると、このプロセス内の全 String に影響する。
class String
  def shout
    upcase + "!!!"
  end
end

result('"ruby".shout', "ruby".shout)
expected('"ruby".shout', "RUBY!!!")
note("この定義はプロセス内の全 String に効く")

# 衝突デモ: 同名メソッドを別箇所で再定義すると、後勝ちになる。
class Array
  def team_tag
    "from_patch_a"
  end
end

tag_before = [1, 2].team_tag

class Array
  def team_tag
    "from_patch_b"
  end
end

tag_after = [1, 2].team_tag
result("Array#team_tag (A定義時)", tag_before)
result("Array#team_tag (B再定義後)", tag_after)
note("同名パッチの読込順で挙動が変わるため、障害時の原因特定コストが上がる")

# 危険例（実行しない）:
# class String
#   def split(*)
#     [] # 既存APIを破壊する実装
#   end
# end
# `String#split` の上書きは、CSV解析・ログ処理など split 前提コード全体に波及する。

# Refinements で拡張範囲を字句スコープへ限定できることを確認するセクション。

# ------------------------------------------------------------
# 4) Refinements（影響範囲を限定）
# ------------------------------------------------------------
section("Refinements（影響範囲を限定）")
# 用語解説:
# - **refine**: 既存クラスへの拡張を refinement モジュール内に定義する仕組み
# - **using**: refinement を現在の字句スコープへ有効化するキーワード
# - **字句スコープ（lexical scope）**: 書かれた場所で決まる有効範囲
#
# なぜこれを学ぶのか:
# モンキーパッチの問題（全体汚染）に対する Ruby の折衷案が refinements。
# 明示的 `using` した lexical scope だけで有効化し、副作用を局所化する。
#
# 何を確認するか:
# using 前は NoMethodError、using 後だけ成功すること。
#
# どう確認するか:
# 先に `"ruby".loud_reverse` を呼んで NoMethodError を確認し、
# `using SafeStringPatch` 後に同じ呼び出しが成功することを比較する。
# refine は「using したスコープ内だけ」にメソッドを有効化する。
module SafeStringPatch
  refine String do
    def loud_reverse
      reverse.upcase
    end
  end
end

begin
  # using 前は NoMethodError になる。
  "ruby".loud_reverse
rescue NoMethodError => e
  result("using 前", e.class)
end

# using 後は同じ呼び出しが成功する。
using SafeStringPatch
result('"ruby".loud_reverse', "ruby".loud_reverse)
expected('"ruby".loud_reverse', "YBUR")
note("`using` の効果は字句スコープ限定で、別ファイルや別スコープへ自動波及しない")

# 3問で「全体影響」と「局所影響」の区別を説明できるか確認するセクション。

# ------------------------------------------------------------
# 5) 理解チェック (3問)
# ------------------------------------------------------------
section("理解チェック (3問)")
# 用語解説:
# - **理解チェック**: 学んだ仕様差を、影響範囲込みで再現説明できるか確認する手順
#
# なぜこれを学ぶのか:
# この章の本質は機能追加そのものではなく、副作用の到達範囲を制御できること。
#
# 何を確認するか:
# - open class と monkey patch の関係
# - `using` 前後の可視性変化
# - 公式ガイド上の用語対応
#
# どう確認するか:
# 3問を先に自分で回答し、`irb` 実行結果と解答例を照合する。

puts "Q1. open class と monkey patch の違いを、影響範囲で説明せよ。"
puts "Q2. `using` 前後で `loud_reverse` の可視性がどう変わるか答えよ。"
puts "Q3. Rails で core extension を読むとき、公式ガイドの章名を答えよ。"
puts ""
puts "【解答例】"
puts "A1. open class は再オープンという仕組み、monkey patch は既存クラス変更を全体へ適用する行為（影響が広い）。"
puts "A2. `using` 前は `NoMethodError`、`using SafeStringPatch` 後はその字句スコープ内だけ呼べる。"
puts "A3. `Active Support Core Extensions`"

puts "\n完了: open class / monkey patch / refinements の差分を確認しました。"
puts "次のステップ: デフォルト引数とキーワード引数（05_default_keyword_splat_args.rb）に進んでください。"
