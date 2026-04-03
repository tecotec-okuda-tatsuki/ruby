# frozen_string_literal: true

# このファイルで学ぶこと:
# - public/private/protected の呼び出し条件と可視性ルールを確認する。
# なぜ学ぶか:
# - 可視性の誤設定は API の意図しない公開や呼び出しエラーにつながるため。
# このファイルを終えるとできること:
# - 公開するメソッドと内部専用メソッドを分離し、呼び出し制約を設計できる。

require_relative "../common/output_helper"
extend LearnOutputHelper

# ------------------------------------------------------------
# 0) Week3-5 / Method Visibility
# ------------------------------------------------------------
# このファイル全体のテーマ:
# Ruby のメソッド可視性（public/private/protected）の実行挙動を確認する。
section("Week3-5 / Method Visibility")

# ------------------------------------------------------------
# 1) 公式リンク
# ------------------------------------------------------------
# 参照先を先に固定し、以降のコードで迷ったときに定義へ戻れるようにするセクション。
section("公式リンク")
# 迷ったときは、必ずここに戻って正確な定義を確認してください。
# public/private/protected の違いは、Ruby のカプセル化の基本です。
doc("https://docs.ruby-lang.org/en/3.3/syntax/modules_and_classes_rdoc.html")
doc("https://docs.ruby-lang.org/en/3.3/Module.html")
doc("https://docs.ruby-lang.org/en/3.3/syntax/calling_methods_rdoc.html")

# 用語解説:
# - **public**: どこからでもレシーバ付きで呼べるメソッド
# - **private**: 外部レシーバ付きでは呼べず、同一オブジェクト文脈の関数形式で呼ぶメソッド
# - **protected**: 同じクラス/サブクラスのインスタンス同士で呼べるメソッド
#
# なぜこれを学ぶのか:
# 可視性を固定すると「公開API」と「内部実装」を分離できる。
# 分離しないと、外部から内部実装が直接呼ばれて変更耐性が下がる。
#
# 何を確認するか:
# - public は外部から直接呼べること
# - private は外部から直接呼べず、クラス内部の関数形式なら呼べること
# - protected はクラス内部で `other.protected_method` の形で比較処理に使えること

# ------------------------------------------------------------
# 2) 可視性サンプルクラス
# ------------------------------------------------------------
class VisibilitySample
  # このメソッドは、同一オブジェクト内部から3種類の可視性メソッドを呼び分ける。
  # 返り値は配列リテラル `[ ... ]` で、各式の評価結果を左から並べたもの。
  def call_all
    [
      public_method_example,     # public: どこからでも呼べる
      private_method_example,    # private: 同一文脈なので関数形式で呼べる
      protected_method_example   # protected: 同一文脈なので呼べる
    ]
  end

  def public_method_example
    "public"
  end

  # private:
  # この行より下で定義するメソッドは private 扱いになる（次の可視性指定まで有効）。
  private

  def private_method_example
    "private"
  end

  # protected:
  # この行より下で定義するメソッドは protected 扱いになる（次の可視性指定まで有効）。
  # 同じクラス/サブクラスのインスタンス同士ならレシーバ付きで呼べる。
  protected

  def protected_method_example
    "protected"
  end

  # public:
  # ここで可視性を public に戻す。以降のメソッドは外部から呼び出せる。
  public

  # 引数 other は「self とは別の VisibilitySample インスタンス」。
  # protected は同系オブジェクト経由で呼べるため、比較処理を実装できる。
  def can_compare_protected?(other)
    protected_method_example == other.protected_method_example
  end
end

# ------------------------------------------------------------
# 3) public / private / protected の違い
# ------------------------------------------------------------
# 可視性ごとの「呼べる/呼べない」を、成功ケースと失敗ケースで分けて確認するセクション。
section("public / private / protected の違い")
# 何を確認するか:
# - `obj.public_method_example` は成功すること
# - `obj.call_all` ではクラス内部から private/protected を呼べること
# - `obj.private_method_example` は NoMethodError になること
# - `obj.protected_method_example` は NoMethodError になること
#
# どう確認するか:
# 成功ケース2つを `result` で確認し、その後に失敗ケース2つを begin-rescue で捕捉して
# 例外クラス（NoMethodError）を出力する。
obj = VisibilitySample.new
obj2 = VisibilitySample.new

result("obj.public_method_example", obj.public_method_example)
result("obj.call_all", obj.call_all.inspect)
result("obj.can_compare_protected?(obj2)", obj.can_compare_protected?(obj2))

begin
  obj.private_method_example
rescue NoMethodError => e
  result("obj.private_method_example", e.class)
end

begin
  obj.protected_method_example
rescue NoMethodError => e
  result("obj.protected_method_example", e.class)
end

expected("obj.public_method_example", "public")
expected("obj.can_compare_protected?(obj2)", "true")

note("private はレシーバ付きで直接呼べない。")
note("protected は同クラス内メソッドから、同クラスの別インスタンスに対して呼べる。")

# ------------------------------------------------------------
# 4) 理解チェック (3問)
# ------------------------------------------------------------
# 3問で知識を再現できるかを確認し、次の章に進む前に理解を固定するセクション。
section("理解チェック (3問)")
# 用語解説:
# - **理解チェック**: 覚えた定義を、実行結果で再現できるか確認する手順
#
# なぜこれを学ぶのか:
# 可視性は文法暗記より「どこから呼べるか」を実行で確認したほうが定着する。
#
# 何を確認するか:
# - private を外部レシーバ付きで呼ぶと NoMethodError になること
# - protected の代表用途が同系オブジェクト比較であること
# - 既定可視性が public であること
#
# どう確認するか:
# まず3問を口頭で答え、その後 `irb` で最小コードを実行して解答例と一致するか確認する。

puts "Q1. `private` メソッドを外から呼ぶとどうなるか。"
puts "Q2. `protected` が使われる代表例を1つ答えよ。"
puts "Q3. `public/private/protected` の既定値はどれか。"
puts ""
puts "【解答例】"
puts "A1. `NoMethodError` になる。"
puts "A2. 同一クラス同士の比較処理（`other.protected_method` を使う場面）で使う。"
puts "A3. `public`"

puts "\n完了: メソッド可視性の前提を確認しました。"
puts "次のステップ: ブロック・Proc・lambda（01_blocks_proc_lambda.rb）に進んでください。"
