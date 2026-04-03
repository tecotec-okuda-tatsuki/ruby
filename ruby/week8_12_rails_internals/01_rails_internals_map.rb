# frozen_string_literal: true

# このファイルで学ぶこと:
# - Rails 内部（Relation/params/middleware/core extension）の全体像を確認する。
# なぜ学ぶか:
# - Rails の挙動をブラックボックスのまま使うと、障害時に原因特定が遅れるため。
# このファイルを終えるとできること:
# - Active Record/Controller/Rack/Active Support の役割分担を説明できる。

require_relative "../common/output_helper"
extend LearnOutputHelper

section("Week8-12 / Rails Internals Map")

section("公式リンク")
# Relation/params/middleware/core extension の一次情報をここに固定する。
# 迷ったときは、必ずここに戻って正確な定義を確認してください。
doc("https://guides.rubyonrails.org/active_record_querying.html")
doc("https://guides.rubyonrails.org/action_controller_overview.html")
doc("https://guides.rubyonrails.org/rails_on_rack.html")
doc("https://guides.rubyonrails.org/active_support_core_extensions.html")

required_libs = {
  "active_record" => "activerecord",
  "action_controller" => "actionpack",
  "rack" => "rack",
  "sqlite3" => "sqlite3"
}

missing = []
required_libs.each do |lib, gem_name|
  begin
    # なぜ:
    # Rails 内部章は依存 gem が多く、最初に不足を明示した方が学習が止まりにくい。
    # 「失敗理由を先に可視化する」ために事前 require チェックを入れている。
    # 依存がなければここで LoadError になる。
    require lib
  rescue LoadError
    missing << gem_name
  end
end

if missing.any?
  section("依存gemチェック")
  # 実行失敗で止めず、必要 gem を明示して終了する。
  result("missing gems", missing.uniq.inspect)
  note("次を実行して再実行: gem install activerecord actionpack rack sqlite3")
  note("このファイルは依存導入後に Relation/params/middleware を実測表示する")
  puts "\n完了: 依存gem不足のため、導入手順を表示しました。"
  exit 0
end

require "active_support/core_ext/object/blank"
require "rack/mock"

section("ActiveRecord::Relation と遅延評価")
# なぜ:
# ActiveRecord は relation を「クエリ計画オブジェクト」として持ち回し、
# 実行タイミングを遅らせることで合成・最適化しやすくしている。
#
# 何を確認する:
# where 時点では未ロード、to_a 実行時に SQL が確定実行されること。
# インメモリ SQLite を使い、1ファイルで完結して検証する。
ActiveRecord::Schema.verbose = false
ActiveRecord::Base.establish_connection(adapter: "sqlite3", database: ":memory:")

ActiveRecord::Schema.define do
  create_table :users, force: true do |t|
    t.string :name
    t.boolean :active, default: false
  end
end

class User < ActiveRecord::Base; end

User.create!(name: "taro", active: true)
User.create!(name: "hanako", active: false)

relation = User.where(active: true)
# to_a 前は未ロード、to_a 後にロード済みへ変わる。
result("relation.class", relation.class)
result("relation.loaded? before to_a", relation.loaded?)
result("relation.to_sql", relation.to_sql)
rows = relation.to_a
result("relation.loaded? after to_a", relation.loaded?)
result("rows.map(&:name)", rows.map(&:name).inspect)
expected("rows.map(&:name)", "[\"taro\"]")

section("ActionController::Parameters")
# なぜ:
# params を plain Hash にせず専用オブジェクトにするのは、
# strong parameters で「受け入れる入力を明示」して mass assignment を防ぐため。
#
# 何を確認する:
# permit 前後で取り扱えるキーが制御されること。
# query string をネスト付きでパースし、Parameters オブジェクトとして扱う。
note("`permit` は許可していないキー（例: `admin=true`）の混入による mass assignment を防ぐ")
raw_query = "user[name]=taro&user[roles][]=admin&user[roles][]=editor&page=2"
parsed = Rack::Utils.parse_nested_query(raw_query)
params = ActionController::Parameters.new(parsed)
permitted = params.permit(:page, user: [:name, { roles: [] }])

result("parsed.class", parsed.class)
result("params.class", params.class)
result("params[:page]", params[:page].inspect)
result("params.dig(:user, :roles)", params.dig(:user, :roles).inspect)
result("permitted.to_h", permitted.to_h.inspect)
expected("params[:page]", '"2"')

section("Rack middleware stack の順序")
# なぜ:
# Rails は Rack 上で動作し、横断関心（ログ/認証/例外処理）を middleware に分離する。
# before/after の入れ子順を理解すると、実リクエストの通過経路を説明できる。
#
# 何を確認する:
# 外側 middleware の before が先、after は最後になること。
# before -> app -> after の入れ子順を trace 配列で可視化する。
class TraceMiddleware
  def initialize(app, name)
    @app = app
    @name = name
  end

  def call(env)
    env["trace"] ||= []
    env["trace"] << "before-#{@name}"
    status, headers, body = @app.call(env)
    env["trace"] << "after-#{@name}"
    [status, headers, body]
  end
end

app = Rack::Builder.new do
  # logger が外側、auth が内側になる。
  use TraceMiddleware, "logger"
  use TraceMiddleware, "auth"
  run lambda { |env|
    env["trace"] << "endpoint"
    [200, { "Content-Type" => "text/plain" }, ["ok"]]
  }
end.to_app

env = Rack::MockRequest.env_for("/users?page=2")
status, _headers, _body = app.call(env)

result("status", status)
result("trace", env["trace"].inspect)
expected("trace", '["before-logger", "before-auth", "endpoint", "after-auth", "after-logger"]')

section("ActiveSupport core extension")
# Rails でよく出る blank?/present? をその場で確認する。
result('"".blank?', "".blank?)
result('"ruby".present?', "ruby".present?)
expected('"".blank?', "true")

section("理解チェック (3問)")
# このセクションでは、この章の理解度を確認します。
# 答えを見る前に、まず自分で考えてみてください。
# 1問目は「to_a/each などの実行タイミング」を具体 API 名で答える。

puts "Q1. `where` 後に SQL が実行されるタイミングを答えよ。"
puts "Q2. `params` が plain Hash ではない理由を答えよ。"
puts "Q3. middleware の before/after の実行順を答えよ。"
puts ""
puts "【解答例】"
puts "A1. Relation が評価されるとき（例: `to_a`, `each`, `first` など）にSQLが実行される。"
puts "A2. strong parameters（`permit`）で受け入れキーを制御し、mass assignment リスクを下げるため。"
puts "A3. 外側before -> 内側before -> endpoint -> 内側after -> 外側after。"

puts "\n完了: Rails 内部の Relation/params/middleware を実測しました。"
puts "次のステップ: Ruby学習の完了！実務での活用に進んでくださいに進んでください。"
