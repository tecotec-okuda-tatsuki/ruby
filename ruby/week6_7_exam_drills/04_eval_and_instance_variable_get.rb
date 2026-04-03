# frozen_string_literal: true

# このファイルで学ぶこと:
# - eval と instance_variable_get/set による動的アクセスを確認する。
# なぜ学ぶか:
# - メタプログラミングでは動的アクセスが必要だが、危険域と安全域の区別が必要なため。
# このファイルを終えるとできること:
# - インスタンス変数を動的に読み書きし、eval 利用箇所のリスクを説明できる。

require_relative "../common/output_helper"
extend LearnOutputHelper

section("Week6-7 / eval and instance_variable_get")

section("公式リンク")
# eval は Kernel、instance_variable_get は Object が一次情報。
# 迷ったときは、必ずここに戻って正確な定義を確認してください。
doc("https://docs.ruby-lang.org/en/3.3/Kernel.html")
doc("https://docs.ruby-lang.org/en/3.3/Object.html")

section("instance_variable_get / instance_variable_set")
# なぜ:
# メタプログラミングやデバッグでは、インスタンス変数へ動的アクセスが必要になる。
#
# 何を確認する:
# Symbol で指定した名前のインスタンス変数を読み書きできること。
class ExamUser
  def initialize(name)
    @name = name
  end
end

user = ExamUser.new("Taro")
result("user.instance_variable_get(:@name)", user.instance_variable_get(:@name))
user.instance_variable_set(:@name, "Hanako")
result("user.instance_variable_get(:@name) after set", user.instance_variable_get(:@name))
expected("instance_variable_set", "Hanako")

section("eval（文字列式の評価）")
# なぜ:
# 文字列式を実行時に評価して値を返す API の挙動を把握する。
#
# 何を確認する:
# 同じスコープ内ローカル変数を eval から参照できること。
x = 10
y = 32
sum = eval("x + y")
result("eval('x + y')", sum)
expected("eval('x + y')", "42")

section("binding を使った eval")
# なぜ:
# ローカル変数スコープを明示して評価したい場面がある。
#
# 何を確認する:
# binding を渡すと、その binding のローカル変数で評価されること。
def build_eval_result(base)
  bonus = 8
  eval("base + bonus", binding)
end

result("build_eval_result(34)", build_eval_result(34))
expected("build_eval_result(34)", "42")
note("`eval` に外部入力を直接渡すと任意コード実行リスクがあるため、入力を直接渡さない。")

section("理解チェック (3問)")
# このセクションでは、この章の理解度を確認します。
# 答えを見る前に、まず自分で考えてみてください。
# 3問目は安全面の回答を必須にする。

puts "Q1. `instance_variable_get(:@name)` は何を返すか。"
puts "Q2. `eval('base + bonus', binding)` で binding を渡す理由を答えよ。"
puts "Q3. `eval` に外部入力をそのまま渡してはいけない理由を答えよ。"
puts ""
puts "【解答例】"
puts "A1. そのオブジェクトが持つ `@name` の現在値を返す。"
puts "A2. 評価対象のスコープ（ローカル変数）を明示するため。"
puts "A3. 任意コード実行につながるため。"

puts "\n完了: eval と instance_variable_get の挙動を確認しました。"
puts "次のステップ: 標準添付ライブラリ（05_stdlib_time_date_singleton_forwardable.rb）に進んでください。"
