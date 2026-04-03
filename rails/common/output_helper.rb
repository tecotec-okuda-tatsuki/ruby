# frozen_string_literal: true

module LearnOutputHelper
  def section(title)
    puts "\n" + ("=" * 72)
    puts title
    puts("=" * 72)
  end

  def result(expression, value)
    puts "#{expression} => #{value}"
  end

  def note(message)
    puts "  - #{message}"
  end

  def bullet(message)
    puts "    * #{message}"
  end

  def doc(url)
    puts "  [doc] #{url}"
  end

  def expected(label, value)
    puts "  [expect] #{label}: #{value}"
  end
end
