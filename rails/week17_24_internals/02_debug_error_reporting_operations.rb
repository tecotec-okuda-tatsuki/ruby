# frozen_string_literal: true

require_relative "../common/output_helper"
extend LearnOutputHelper

# ------------------------------------------------------------
# 0) Week17-24: 障害対応 / 運用
# ------------------------------------------------------------
section("Week17-24: 障害対応 / 運用")
# なぜこれを学ぶのか:
# 本番運用では、障害をゼロにするより「短時間で検知・切り分け・復旧する力」が重要です。
# 調査手順を固定すると、再現性のある運用ができます。
#
# Rails の設計思想:
# Rails は debug / log / error report の観測ポイントを標準で提供します。
# 手順を決めて使うことで、感覚ではなく記録ベースで対応できます。
#
# 用語解説:
# - **debugger**: 実行中に停止して状態を確認する道具
# - **error report**: 例外情報を外部サービスへ送る仕組み
# - **p95**: 応答時間の95パーセンタイル値（遅い側の実感に近い指標）
#
# このセクションで確認すること:
# - 障害調査と性能比較の手順を固定する
puts <<~TEXT
  このファイルは「運用できるRails開発者」になるための導入です。
  debugger / logger / Rails.error.report / 性能比較の型を扱います。
TEXT

# ------------------------------------------------------------
# 1) 公式一次情報
# ------------------------------------------------------------
section("1. 公式一次情報")
# なぜこれを学ぶのか:
# 障害対応は「思い込み」で進めると復旧が遅れます。
# 公式の観測機能に沿って調査手順を固定します。
[
  "https://guides.rubyonrails.org/debugging_rails_applications.html",
  "https://guides.rubyonrails.org/error_reporting.html",
  "https://guides.rubyonrails.org/tuning_performance_for_deployment.html"
].each { |url| doc(url) }

# ------------------------------------------------------------
# 2) debugger -> logger -> report の調査順
# ------------------------------------------------------------
section("2. debugger -> logger -> report の調査順")
# なぜこれを学ぶのか:
# いきなり監視ツールだけを見ると、再現条件が曖昧なままになります。
# まずローカル再現し、次にログで追跡し、最後に報告へつなげる順が安定します。
#
# このサンプルで確認すること:
# - 1つの不具合を3段階で調査する流れを理解する

def inspect_bug(status)
  puts "[debugger] status=#{status.inspect}"
  puts "[logger] request_id=req-1001 user_id=7"
  raise "invalid status" unless %w[todo doing done].include?(status)
rescue RuntimeError => e
  puts "[Rails.error.report] class=#{e.class} message=#{e.message}"
end

inspect_bug("todo")
inspect_bug("unknown")
note("障害調査は『再現 -> 観測 -> 報告』の順で記録する")

# ------------------------------------------------------------
# 3) Puma / YJIT / allocator の前提
# ------------------------------------------------------------
section("3. Puma / YJIT / allocator の前提")
# なぜこれを学ぶのか:
# アプリ改善はコードだけでは不十分で、ランタイム設定の影響も大きいです。
# Puma・YJIT・allocator をセットで比較しないと、改善要因を特定できません。
#
# 用語解説:
# - **Puma threads/workers**: 同時処理数を決める設定
# - **YJIT**: Ruby の JIT コンパイラ（Ruby 3.3以降で利用可能）
# - **allocator**: メモリ確保の実装（例: jemalloc）
#
# このサンプルで確認すること:
# - 比較対象の設定値を構造化して扱える
puma_config = {
  threads: "3:3",
  workers: 2,
  preload_app: true
}

result("puma_config[:threads]", puma_config[:threads])
result("puma_config[:workers]", puma_config[:workers])
expected("puma_config[:workers]", 2)
note("Ruby 3.3+ では `RUBY_YJIT_ENABLE=1` を候補にして比較する")
note("allocator は jemalloc など複数候補で同一条件比較する")

# ------------------------------------------------------------
# 4) 負荷比較の型
# ------------------------------------------------------------
section("4. 負荷比較の型")
# なぜこれを学ぶのか:
# 「速くなった気がする」は再現できないため、性能改善として扱えません。
# 同一シナリオで baseline と比較値を記録し、差分を数値で判断します。
#
# このサンプルで確認すること:
# - p95 と RSS を並べて改善効果を比較する
benchmark_runs = [
  { config: "baseline", p95_ms: 420, rss_mb: 380 },
  { config: "puma+YJIT+allocator", p95_ms: 310, rss_mb: 330 }
]

benchmark_runs.each do |run|
  puts "[#{run[:config]}] p95=#{run[:p95_ms]}ms rss=#{run[:rss_mb]}MB"
end

delta = benchmark_runs[0][:p95_ms] - benchmark_runs[1][:p95_ms]
result("p95改善(ms)", delta)
expected("p95改善(ms)", 110)

# ------------------------------------------------------------
# 5) 本番前チェック
# ------------------------------------------------------------
section("5. 本番前チェック")
# なぜこれを学ぶのか:
# 計測条件を固定しないと、改善値の比較が無効になります。
# デプロイ前にチェックリストを通すと、見落としを減らせます。
#
# このセクションで確認すること:
# - 最低限の運用前チェック項目を固定する
checklist = [
  "同一シナリオで2回以上の負荷計測を取得する",
  "計測条件（CPU / Ruby / Puma設定）を記録する",
  "例外通知先（Sentry等）で受信確認する",
  "遅いSQLとN+1をログで再確認する"
]
checklist.each { |item| bullet(item) }

# ------------------------------------------------------------
# 6) 次の実務アクション（TeamBoard）
# ------------------------------------------------------------
section("6. 次の実務アクション（TeamBoard）")
# このセクションで確認すること:
# - 障害対応と性能改善を日常運用に落とし込む
note("if 障害が発生した then 再現条件・request_id・例外クラスを同じメモに記録する")
note("if 原因が不明 then debuggerで状態確認し、同時にloggerの時系列を確認する")
note("if 例外を検知した then Rails.error.report 経由で通知し、再発条件をissue化する")
note("if 性能改善を実施した then baselineとのp95/RSS差分を同一条件で2回以上測定する")

puts "\n完了: 障害対応と運用の基礎を学習しました。"
