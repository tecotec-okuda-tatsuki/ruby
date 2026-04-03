# frozen_string_literal: true

# このファイルで学ぶこと:
# - IO/File/Dir の読み書きとファイル操作の基本を確認する。
# なぜ学ぶか:
# - 入出力処理は失敗時の例外やパス誤りが多く、基本操作の精度が必要なため。
# このファイルを終えるとできること:
# - ファイル作成・読込・追記・列挙を安全に実装し、失敗時の挙動を確認できる。

require "fileutils"
require_relative "../common/output_helper"
extend LearnOutputHelper

# ------------------------------------------------------------
# 0) Week4 / IO and File
# ------------------------------------------------------------
section("Week4 / IO and File")


# ------------------------------------------------------------
# 1) 公式リンク
# ------------------------------------------------------------
section("公式リンク")
# 迷ったときは、必ずここに戻って正確な定義を確認してください。
# ファイルI/Oは、実務で頻繁に使う基本操作です。
doc("https://docs.ruby-lang.org/en/3.3/IO.html")
doc("https://docs.ruby-lang.org/en/3.3/File.html")
doc("https://docs.ruby-lang.org/en/3.3/Dir.html")

# ------------------------------------------------------------
# 2) File の基本操作
# ------------------------------------------------------------
section("File の基本操作")
tmp_dir = File.join(__dir__, "tmp_data")
FileUtils.mkdir_p(tmp_dir)
sample_path = File.join(tmp_dir, "scores.txt")

File.write(sample_path, "10\n20\n30\n")
content = File.read(sample_path)
result("File.exist?(sample_path)", File.exist?(sample_path))
result("content.lines.size", content.lines.size)
expected("content.lines.size", "3")

# ------------------------------------------------------------
# 3) Dir.glob でファイル一覧
# ------------------------------------------------------------
section("Dir.glob でファイル一覧")
paths = Dir.glob(File.join(tmp_dir, "*.txt"))
result("paths.size", paths.size)
result("paths.first.end_with?('.txt')", paths.first.end_with?(".txt"))
expected("paths.size", "1")

# ------------------------------------------------------------
# 4) 実ファイル処理課題（模範例）
# ------------------------------------------------------------
section("実ファイル処理課題（模範例）")
# 課題: scores.txt の各行を整数化し、合計と平均を出す
scores = File.readlines(sample_path, chomp: true).map(&:to_i)
sum = scores.sum
avg = sum / scores.size.to_f
result("sum", sum)
result("avg", avg)
expected("sum", "60")

# ------------------------------------------------------------
# 5) 理解チェック (3問)
# ------------------------------------------------------------
section("理解チェック (3問)")
# このセクションでは、この章の理解度を確認します。
# 答えを見る前に、まず自分で考えてみてください。

puts "Q1. `File.read` と `File.readlines` の違いを答えよ。"
puts "Q2. `Dir.glob('*.txt')` は何を返すか。"
puts "Q3. ファイル処理で先に確認するとよい `File` メソッドを1つ答えよ。"
puts ""
puts "【解答例】"
puts "A1. `read` は文字列全体、`readlines` は行配列を返す。"
puts "A2. パターンに一致するファイルパスの配列。"
puts "A3. 例: `File.exist?`。"

puts "\n完了: IO / File の基礎を確認しました。"
puts "次のステップ: 正規表現（04_regexp.rb）に進んでください。"
