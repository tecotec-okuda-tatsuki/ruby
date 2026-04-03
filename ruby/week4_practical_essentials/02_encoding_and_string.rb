# frozen_string_literal: true

# このファイルで学ぶこと:
# - Encoding と String 操作の基本挙動を確認する。
# なぜ学ぶか:
# - 文字化けやエンコード不一致は本番データ破損につながるため。
# このファイルを終えるとできること:
# - 文字列の encoding を確認し、変換エラー時の扱いを含めて処理できる。

require_relative "../common/output_helper"
extend LearnOutputHelper

# ------------------------------------------------------------
# 0) Week4 / Encoding and String
# ------------------------------------------------------------
section("Week4 / Encoding and String")


# ------------------------------------------------------------
# 1) 公式リンク
# ------------------------------------------------------------
section("公式リンク")
# 迷ったときは、必ずここに戻って正確な定義を確認してください。
# 文字エンコーディングは、国際化対応で必須の知識です。
doc("https://docs.ruby-lang.org/en/3.3/Encoding.html")
doc("https://docs.ruby-lang.org/en/3.3/String.html")

# ------------------------------------------------------------
# 2) 文字列のエンコーディングを確認
# ------------------------------------------------------------
section("文字列のエンコーディングを確認")
text = "こんにちは"
result("text.encoding", text.encoding)
expected("text.encoding", "UTF-8")

# ------------------------------------------------------------
# 3) encode で変換
# ------------------------------------------------------------
section("encode で変換")
sjis = text.encode("Shift_JIS")
utf8_back = sjis.encode("UTF-8")
result("sjis.encoding", sjis.encoding)
result("utf8_back", utf8_back)
expected("utf8_back", "こんにちは")

# ------------------------------------------------------------
# 4) force_encoding の注意点
# ------------------------------------------------------------
section("force_encoding の注意点")
bytes = "abc".dup.force_encoding("ASCII-8BIT")
result("bytes.encoding", bytes.encoding)
note("`force_encoding` はバイト列の解釈を変えるだけで、実データを変換しない。変換には `encode` を使う。")

# ------------------------------------------------------------
# 5) 理解チェック (3問)
# ------------------------------------------------------------
section("理解チェック (3問)")
# このセクションでは、この章の理解度を確認します。
# 答えを見る前に、まず自分で考えてみてください。

puts "Q1. `encode` と `force_encoding` の違いを答えよ。"
puts "Q2. `String#encoding` で何が分かるか。"
puts "Q3. UTF-8 以外の文字コードを扱うときの基本手順を答えよ。"
puts ""
puts "【解答例】"
puts "A1. `encode` は実データを変換し、`force_encoding` は解釈ラベルだけ変更する。"
puts "A2. その文字列がどの文字コードとして解釈されるか。"
puts "A3. 入力の encoding を確認し、必要な encoding に `encode` して処理する。"

puts "\n完了: 文字コードの基礎を確認しました。"
puts "次のステップ: ファイルI/O（03_io_and_file.rb）に進んでください。"
