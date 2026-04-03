# frozen_string_literal: true

# 1次情報（公式）:
# - Rubyリファレンスマニュアル: https://docs.ruby-lang.org/ja/latest/
# - 変数と定数: https://docs.ruby-lang.org/ja/latest/doc/spec=2fvariables.html
# - スコープ: https://docs.ruby-lang.org/ja/latest/doc/spec=2fscope.html

puts "=== Ruby: 変数と定数のサンプル ==="
puts

# ------------------------------------------------------------
# 0) まずはRuby特有の基本構文（このページ外の補足）
# ------------------------------------------------------------
# - "#{...}" は「文字列補間」: 文字列の中で式を評価できます
# - :symbol は「シンボル」: 軽量でイミュータブルな識別子です
# - { ... } / do ... end は「ブロック」: 繰り返しや処理のまとまりを渡せます

name = "Ruby"
lang = :ruby # シンボル（文字列と違い、同じ意味のラベル用途でよく使う）
3.times { |i| puts "[補足] #{i + 1}回目: #{name} / #{lang}" }
puts

# ------------------------------------------------------------
# 1) ローカル変数
# ------------------------------------------------------------
# 小文字 or _ で始まる名前はローカル変数です。

puts "--- 1) ローカル変数 ---"
greeting = "こんにちは"
puts greeting

# 「まだ代入していない名前」は、Rubyはメソッド呼び出しとして解釈します。
# そのため、未定義だと NameError になります（初心者がよくハマるポイント）。
begin
  puts not_defined_local
rescue NameError => e
  puts "[例] 未定義のローカル変数参照: #{e.class} (#{e.message})"
end

# 代入が実行されなくても「ローカル変数としては宣言された」扱いになります。
v = 1 if false
puts "defined?(v): #{defined?(v)}" # => "local-variable"
puts "vの値: #{v.inspect}" # => nil
puts

# ブロックスコープの例（公式ページの挙動）
2.times do
  puts "defined?(block_var) before assign: #{defined?(block_var).inspect}"
  block_var = 1
  puts "block_var after assign: #{block_var}"
end
puts

# ------------------------------------------------------------
# 2) インスタンス変数 (@name)
# ------------------------------------------------------------
# - 特定オブジェクトに属する変数
# - 初期化前に読むと nil

puts "--- 2) インスタンス変数 ---"
class User
  def initialize(name)
    @name = name
  end

  def show_name
    puts "@name: #{@name}"
  end

  def show_uninitialized
    # @age は代入していないので nil
    puts "@age (未初期化): #{@age.inspect}"
  end
end

user = User.new("Taro")
user.show_name
user.show_uninitialized
puts

# ------------------------------------------------------------
# 3) クラス変数 (@@name)
# ------------------------------------------------------------
# - クラスとそのサブクラスで共有される値
# - 変更が全体に影響するため、初心者のうちは使いすぎ注意

puts "--- 3) クラス変数 ---"
class Animal
  @@count = 0

  def initialize
    @@count += 1
  end

  def self.count
    @@count
  end
end

class Dog < Animal; end
class Cat < Animal; end

Dog.new
Cat.new
Cat.new
puts "Animal.count: #{Animal.count}" # => 3
puts

# ------------------------------------------------------------
# 4) グローバル変数 ($name)
# ------------------------------------------------------------
# - どこからでも見える変数
# - 便利ですが、予期せぬ変更が起きやすいので実務では慎重に

puts "--- 4) グローバル変数 ---"
$app_mode = "development"

def print_app_mode
  puts "$app_mode in method: #{$app_mode}"
end

print_app_mode
$app_mode = "production"
print_app_mode
puts

# ------------------------------------------------------------
# 5) 擬似変数（self, nil, true, false, __FILE__ など）
# ------------------------------------------------------------
# 代入できない特別な値たちです。

puts "--- 5) 擬似変数 ---"
puts "self (トップレベル): #{self}"
puts "__FILE__: #{__FILE__}"
puts "__LINE__(この行番号): #{__LINE__}"
puts "nil.class: #{nil.class}, true.class: #{true.class}, false.class: #{false.class}"
puts

# ------------------------------------------------------------
# 6) 定数 (大文字で始まる名前)
# ------------------------------------------------------------
# - 再代入はできるが警告が出る（定数としては非推奨）
# - 通常は変更しない前提で使います

puts "--- 6) 定数 ---"
APP_NAME = "MyRubyApp"
puts "APP_NAME: #{APP_NAME}"

module Config
  VERSION = "1.0.0"
end

puts "Config::VERSION: #{Config::VERSION}"
puts

# ------------------------------------------------------------
# 7) 定数探索の優先順位（初心者向け簡易版）
# ------------------------------------------------------------
# - 何も付けない X: ネスト（内側->外側）を探す
# - ::X: トップレベル（Object）起点で探す
# - A::X: A を起点に探す

puts "--- 7) 定数探索 ---"
X = "top-level X"

module Outer
  X = "Outer::X"

  module Inner
    X = "Inner::X"

    def self.demo
      puts "X (内側優先): #{X}" # Inner::X
      puts "::X (トップレベル): #{::X}" # top-level X
      puts "Outer::X: #{Outer::X}"
    end
  end
end

Outer::Inner.demo
puts

# ------------------------------------------------------------
# 8) おまけ: よく出るRuby構文（初心者向け）
# ------------------------------------------------------------
# 公式の「変数と定数」ページ外ですが、読みやすさのために少しだけ紹介。

puts "--- 8) おまけ構文 ---"

# if修飾子: 「1行で条件を書く」Rubyらしい書き方
message = "短い文法"
puts message if message.length < 10

# unless: ifの反対（「〜でなければ」）
logged_in = false
puts "ログインしてください" unless logged_in

# case式: 複数条件の分岐
score = 82
grade =
  case score
  when 90..100 then "A"
  when 80..89 then "B"
  else "C以下"
  end
puts "grade: #{grade}"

puts
puts "=== サンプル終了 ==="
