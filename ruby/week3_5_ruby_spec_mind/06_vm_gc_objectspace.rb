# frozen_string_literal: true

# このファイルで学ぶこと:
# - RubyVM/GC/ObjectSpace を使って実行基盤の状態を観測する。
# なぜ学ぶか:
# - メモリ増加や GC 停止時間の問題は、観測なしでは原因特定できないため。
# このファイルを終えるとできること:
# - ObjectSpace と GC 情報から、メモリ挙動を数値ベースで確認できる。

require "objspace"
require_relative "../common/output_helper"
extend LearnOutputHelper

# このファイル全体のテーマ: Ruby 実行基盤（VM/GC/ObjectSpace）を観測コマンドで確認する。

# ------------------------------------------------------------
# 0) Week3-5 / RubyVM, GC, ObjectSpace
# ------------------------------------------------------------
section("Week3-5 / RubyVM, GC, ObjectSpace")

# ------------------------------------------------------------
# 1) 公式リンク
# ------------------------------------------------------------
# 仕様参照先を固定し、実装依存（CRuby依存）で迷ったときに戻るセクション。
section("公式リンク")
# VM/GC/ObjectSpace は CRuby 依存の差が出るため公式を併読する。
# 迷ったときは、必ずここに戻って正確な定義を確認してください。
doc("https://docs.ruby-lang.org/en/3.3/RubyVM.html")
doc("https://docs.ruby-lang.org/en/3.3/GC.html")
doc("https://docs.ruby-lang.org/en/3.3/ObjectSpace.html")

# Ruby ソースが VM 命令列へ変換されることを確認するセクション。

# ------------------------------------------------------------
# 2) RubyVM::InstructionSequence
# ------------------------------------------------------------
section("RubyVM::InstructionSequence")
if defined?(RubyVM::InstructionSequence)
  # 用語解説:
  # - **InstructionSequence（命令列）**: Ruby コードを VM が実行可能な命令へ変換した表現
  #
  # なぜこれを学ぶのか:
  # Ruby は最終的に VM 命令列として実行される。
  # 高レベル構文を低レベル命令へ落として観測すると、実行モデル理解が深まる。
  #
  # 何を確認するか:
  # `1 + 2` が disasm でき、終了命令（leave）を含むこと。
  #
  # どう確認するか:
  # `RubyVM::InstructionSequence.compile("1 + 2")` の `disasm` を表示し、
  # 文字列中に `"leave"` が含まれるか真偽値で確認する。
  # Ruby ソースを VM 命令列へコンパイルし、実際の命令を表示する。
  iseq = RubyVM::InstructionSequence.compile("1 + 2")
  lines = iseq.disasm.lines.first(8)
  puts lines.join
  result("disasm include?('leave')", iseq.disasm.include?("leave"))
  expected("disasm include?('leave')", "true")
else
  note("この Ruby 実装では RubyVM::InstructionSequence が利用できない")
end

# GC 統計値で回収サイクル進行を確認するセクション。

# ------------------------------------------------------------
# 3) GC.stat
# ------------------------------------------------------------
section("GC.stat")
# 用語解説:
# - **GC（Garbage Collection）**: 参照されなくなったオブジェクトを自動回収する仕組み
# - **GC.stat(:count)**: GC が走った回数カウンタ
#
# なぜこれを学ぶのか:
# 自動メモリ管理は「見えにくい」ので、統計値で観測して挙動を掴む。
# count を見れば GC サイクルの進行を定量的に追える。
#
# 何を確認するか:
# 明示 GC.start 後に count が増える（または少なくとも減らない）こと。
#
# どう確認するか:
# `GC.stat(:count)` を `GC.start` の前後で比較し、`after_count >= before_count` を確認する。
# GC 実行回数カウンタを、GC.start 前後で比較する。
before_count = GC.stat(:count)
50_000.times { Object.new }
GC.start
after_count = GC.stat(:count)
result("before_count", before_count)
result("after_count", after_count)
result("after_count >= before_count", after_count >= before_count)
expected("after_count >= before_count", "true")

# ObjectSpace でプロセス内オブジェクト数を型別に観測するセクション。

# ------------------------------------------------------------
# 4) ObjectSpace
# ------------------------------------------------------------
section("ObjectSpace")
# 用語解説:
# - **ObjectSpace**: Ruby プロセス内のオブジェクト情報を走査・集計する API
#
# なぜこれを学ぶのか:
# ObjectSpace は「今プロセスに何が何個あるか」を直接見るための診断窓口。
# メモリリーク調査や生成量の見積もりに役立つ。
#
# 何を確認するか:
# 文字列・配列など基本型オブジェクトが実際に計上されていること。
#
# どう確認するか:
# `ObjectSpace.count_objects` で型別件数を取得し、`T_STRING/T_ARRAY` が 0 より大きいか確認する。
# 現在のプロセス内オブジェクト数を型別に観測する。
counts = ObjectSpace.count_objects
result("counts[:T_STRING] > 0", counts[:T_STRING] > 0)
result("counts[:T_ARRAY] > 0", counts[:T_ARRAY] > 0)
expected("counts[:T_STRING] > 0", "true")

# 3問で観測コマンドの意味を説明できるか確認するセクション。

# ------------------------------------------------------------
# 5) 理解チェック (3問)
# ------------------------------------------------------------
section("理解チェック (3問)")
# 用語解説:
# - **理解チェック**: 観測結果の意味を、自分の言葉で再説明できるか確認する手順
#
# なぜこれを学ぶのか:
# VM/GC/ObjectSpace は値だけ見ると誤読しやすいため、用途と意味の対応付けが必要。
#
# 何を確認するか:
# - disasm の用途
# - GC count の意味
# - ObjectSpace 型カウントの意味
#
# どう確認するか:
# 3問を回答後、実際に観測コマンドを実行して出力と解答例の対応を確認する。

puts "Q1. `RubyVM::InstructionSequence.compile('1 + 2').disasm` の用途を答えよ。"
puts "Q2. `GC.stat(:count)` が表す値を答えよ。"
puts "Q3. `ObjectSpace.count_objects[:T_STRING]` が何を表すか答えよ。"
puts ""
puts "【解答例】"
puts "A1. RubyコードがどんなVM命令列にコンパイルされるかを観測・確認する用途。"
puts "A2. プロセス開始以降のGC実行回数（カウンタ）。"
puts "A3. 現在プロセス内に存在する `T_STRING` オブジェクト数（スナップショット値）。"

puts "\n完了: VM 命令列・GC・ObjectSpace の観測を実行しました。"
puts "次のステップ: Week4 実務必須トピック（Thread/Encoding/IO/Regexp/PatternMatching）に進んでください。"
