# frozen_string_literal: true

require_relative "../common/output_helper"
extend LearnOutputHelper

# ------------------------------------------------------------
# 0) Week17-24: 内部仕様（初期化 / Zeitwerk / Instrumentation / Rack）
# ------------------------------------------------------------
section("Week17-24: 内部仕様（初期化 / Zeitwerk / Instrumentation / Rack）")
# なぜこれを学ぶのか:
# 実務トラブルでは「動くコードを書ける」だけでは不十分です。
# 起動順と内部機構を説明できないと、障害時に原因箇所を絞れません。
#
# Rails の設計思想:
# Rails は規約と自動化で生産性を上げますが、内部は明確な段階で起動します。
# どの層で何が起きるかを把握すると、設定ミスの切り分けが速くなります。
#
# 用語解説:
# - **Initialization**: アプリ起動時の設定読み込み手順
# - **Zeitwerk**: 定数名とファイル名の規約で自動読み込みする仕組み
# - **Instrumentation**: イベント計測の仕組み
# - **Rack**: Rails が乗っている Web インターフェース仕様
#
# このセクションで確認すること:
# - 起動順 / autoload / 計測 / Rack の接続関係を説明できる
puts <<~TEXT
  ここは Rails の内部理解を固めるフェーズです。
  目的は「黒魔術に見える挙動」を、順序と規約で説明できる状態にすることです。
TEXT

# ------------------------------------------------------------
# 1) 公式一次情報
# ------------------------------------------------------------
section("1. 公式一次情報")
# なぜこれを学ぶのか:
# 内部仕様はバージョン差分の影響が出やすいため、公式ガイドを基準に追跡します。
[
  "https://guides.rubyonrails.org/initialization.html",
  "https://guides.rubyonrails.org/configuring.html",
  "https://guides.rubyonrails.org/autoloading_and_reloading_constants.html",
  "https://guides.rubyonrails.org/active_support_instrumentation.html",
  "https://guides.rubyonrails.org/rails_on_rack.html",
  "https://api.rubyonrails.org/classes/ActiveRecord/Base.html"
].each { |url| doc(url) }

# ------------------------------------------------------------
# 2) Rails起動シーケンス（概念）
# ------------------------------------------------------------
section("2. Rails起動シーケンス（概念）")
# なぜこれを学ぶのか:
# 設定を置く場所を間違えると、環境ごとに挙動が変わります。
# 起動順を知ると「その設定はいつ評価されるか」を正確に判断できます。
#
# このサンプルで確認すること:
# - 起動処理の大まかな順番を説明できる
boot_sequence = [
  "config/boot.rb",
  "config/application.rb",
  "config/environment.rb",
  "config/environments/development.rb など",
  "config/initializers/*.rb",
  "Rack middleware stack 構築",
  "アプリ起動（server / console / runner）"
]

boot_sequence.each_with_index { |step, index| puts "  #{index + 1}. #{step}" }
note("初期化順を理解すると、設定追加時の配置ミスを減らせる")

# ------------------------------------------------------------
# 3) Zeitwerk（autoloading）の核心
# ------------------------------------------------------------
section("3. Zeitwerk（autoloading）の核心")
# なぜこれを学ぶのか:
# 定数名とファイル名が不一致だと、本番だけで NameError が発生することがあります。
# 規約を守ると `require` を手で書かずに読み込み整合性を維持できます。
#
# Rails の設計思想:
# Rails は「命名規約を守る限り自動接続される」体験を重視しています。
# Zeitwerk はその中心機能です。
#
# 用語解説:
# - **定数**: クラス名・モジュール名など先頭大文字の識別子
# - **namespace**: モジュールによる名前空間分割（例: `Admin::UsersController`）
#
# このサンプルで確認すること:
# - ファイル名から期待される定数名を推測できる
puts <<~TEXT
  例:
    app/services/task_report_builder.rb -> TaskReportBuilder
    app/policies/task_policy.rb -> TaskPolicy

  ハマりやすい点:
    - ファイル名とクラス名の不一致
    - ディレクトリ構造と namespace の不一致
    - 手動 require の混在
TEXT

def zeitwerk_expected_constant(path)
  path.sub(".rb", "").split("/").last.split("_").map(&:capitalize).join
end

result("zeitwerk_expected_constant('task_policy.rb')", zeitwerk_expected_constant("task_policy.rb"))
result("zeitwerk_expected_constant('task_report_builder.rb')", zeitwerk_expected_constant("task_report_builder.rb"))
expected("zeitwerk_expected_constant('task_policy.rb')", "TaskPolicy")

# ------------------------------------------------------------
# 4) Instrumentation（計測）の入口
# ------------------------------------------------------------
section("4. Instrumentation（計測）の入口")
# なぜこれを学ぶのか:
# 性能問題は体感ではなく計測値で判断しないと改善効果を比較できません。
# イベント計測を入れると、どこに時間がかかっているか定量化できます。
#
# 用語解説:
# - **event**: 計測対象の識別名（例: `sql.active_record`）
# - **payload**: イベントに添える追加情報
#
# このサンプルで確認すること:
# - イベント購読と実行時間計測の流れを理解する
module TinyNotifications
  @subscribers = {}

  class << self
    def subscribe(event, &block)
      @subscribers[event] ||= []
      @subscribers[event] << block
    end

    def instrument(event, payload = {})
      started_at = Process.clock_gettime(Process::CLOCK_MONOTONIC)
      result_value = yield if block_given?
      finished_at = Process.clock_gettime(Process::CLOCK_MONOTONIC)
      duration_ms = ((finished_at - started_at) * 1000).round(2)
      (@subscribers[event] || []).each { |subscriber| subscriber.call(event, duration_ms, payload) }
      result_value
    end
  end
end

TinyNotifications.subscribe("sql.active_record") do |event, duration, payload|
  puts "[#{event}] #{duration}ms / #{payload[:sql]}"
end

TinyNotifications.instrument("sql.active_record", sql: "SELECT * FROM tasks WHERE status = 'todo'") do
  sleep(0.01)
end

note("Rails本体では ActiveSupport::Notifications.subscribe を使って同様に計測する")

# ------------------------------------------------------------
# 5) Rack境界の感覚
# ------------------------------------------------------------
section("5. Rack境界の感覚")
# なぜこれを学ぶのか:
# Rails は Rack アプリとして実行され、middleware が前後処理を担います。
# ここを理解すると、認証・監視・ヘッダ付与の実装場所を判断できます。
#
# このサンプルで確認すること:
# - middleware -> app の呼び出し連鎖を追える
class RequestIdMiddleware
  def call(env)
    request_id = "req-#{rand(1000..9999)}"
    puts "[middleware] request_id=#{request_id} path=#{env[:path]}"
    yield(env)
  end
end

app = lambda do |env|
  puts "[app] handling #{env[:path]}"
  [200, {}, ["ok"]]
end

RequestIdMiddleware.new.call(path: "/projects") { |env| app.call(env) }
note("`bin/rails middleware` を実行すると実際のスタックを確認できる")

# ------------------------------------------------------------
# 6) ActiveRecord::Base を読むときの視点
# ------------------------------------------------------------
section("6. ActiveRecord::Base を読むときの視点")
# なぜこれを学ぶのか:
# モデルの挙動を深く理解するには、基底クラスの責務を把握する必要があります。
#
# このセクションで確認すること:
# - API ドキュメントを読むときの観点を固定する
bullet("命名規約で table 名をどう推論するか")
bullet("attribute メソッドをいつ生成するか")
bullet("association macro がどのメソッドを増やすか")
bullet("ApplicationRecord を挟む意味（共通設定の集約）")

# ------------------------------------------------------------
# 7) 次の実務アクション（TeamBoard）
# ------------------------------------------------------------
section("7. 次の実務アクション（TeamBoard）")
# このセクションで確認すること:
# - 内部仕様の理解を実プロジェクトで検証する
note("if 設定の反映順で迷う then config/initializers を読み、起動順と照合する")
note("if NameError が出る then ファイル名・クラス名・namespace がZeitwerk規約に一致しているか確認する")
note("if SQLが遅い then ActiveSupport::Notifications で duration とSQL文を記録する")
note("if middlewareの役割が曖昧 then bin/rails middleware の出力を1行ずつ説明する")

puts "\n完了: Week17-24 の内部仕様マップを学習しました。"
