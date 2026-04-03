# frozen_string_literal: true

# 1次情報（公式）:
# - Ruby Documentation: https://docs.ruby-lang.org/en/3.3/
# - Ruby Syntax: https://docs.ruby-lang.org/en/3.3/syntax_rdoc.html

module LearnOutputHelper
  # セクション見出しを統一フォーマットで出力する。
  def section(title)
    puts "\n" + ("=" * 60)
    puts title
    puts ("=" * 60)
  end

  # 式と値を 1 行で表示し、比較しやすくする。
  def result(expression, value)
    puts "#{expression} => #{value}"
  end

  # 補足説明を箇条書き風に表示する。
  def note(message)
    puts "  - #{message}"
  end

  # 参照すべき一次情報の URL を表示する。
  def doc(url)
    puts "  [doc] #{url}"
  end

  # 実行結果の期待値を表示する（assert ではなく、手動照合用の表示）。
  def expected(label, value)
    puts "  [expect] #{label}: #{value}"
  end
end
