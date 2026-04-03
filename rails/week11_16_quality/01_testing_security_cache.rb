# frozen_string_literal: true

require_relative "../common/output_helper"
extend LearnOutputHelper

# ------------------------------------------------------------
# 0) Week11-16: 品質（テスト / セキュリティ / キャッシュ / Cable）
# ------------------------------------------------------------
section("Week11-16: 品質（テスト / セキュリティ / キャッシュ / Cable）")
# なぜこれを学ぶのか:
# 機能追加だけを続けると、回帰バグ・脆弱性・性能劣化が累積します。
# 品質投資を先送りしないことが、運用コストを抑える最短ルートです。
#
# Rails の設計思想:
# Rails は「作る速さ」だけでなく「守る仕組み」を標準で提供します。
# テスト、セキュリティ対策、キャッシュ、Cable を組み合わせて品質を維持します。
#
# 用語解説:
# - **回帰バグ**: 既存機能が変更で壊れる不具合
# - **脆弱性**: 悪用可能な設計や実装上の欠陥
# - **N+1**: 親1回 + 子N回の不要クエリが発生する問題
#
# このセクションで確認すること:
# - 品質強化を4領域に分けて学ぶ理由を理解する
puts <<~TEXT
  ここは「動く」から「壊れない・守れる・速い」に進むフェーズです。
  実務ではこのフェーズの精度が、運用負荷を大きく左右します。
TEXT

# ------------------------------------------------------------
# 1) 公式一次情報
# ------------------------------------------------------------
section("1. 公式一次情報")
# なぜこれを学ぶのか:
# 品質領域はツールや流儀が多いため、公式ガイドを基準に運用を揃えます。
[
  "https://guides.rubyonrails.org/testing.html",
  "https://guides.rubyonrails.org/security.html",
  "https://guides.rubyonrails.org/caching_with_rails.html",
  "https://guides.rubyonrails.org/action_cable_overview.html"
].each { |url| doc(url) }

# ------------------------------------------------------------
# 2) テスト戦略の全体像
# ------------------------------------------------------------
section("2. テスト戦略の全体像")
# なぜこれを学ぶのか:
# すべてを system test で書くと遅く、すべてを model test で書くと保証範囲が不足します。
# 粒度ごとに責務を分けると、失敗箇所を短時間で特定できます。
#
# 用語解説:
# - **Model test**: モデル単体の振る舞いを検証
# - **Request test**: ルーティング・認証・レスポンスを検証
# - **System test**: ユーザー操作の一連の流れを検証
#
# このサンプルで確認すること:
# - 各テスト層の守備範囲を説明できる
layers = [
  "Model test: validation / association / query の正しさ",
  "Request test: ルーティング + 認証 + HTTPステータス",
  "System test: ユーザー操作シナリオ",
  "Job / Mailer test: 非同期処理と通知内容",
  "Security test: 認証 / 認可 / session fixation 対策",
  "Performance test: N+1 とキャッシュヒット率の観測"
]
layers.each_with_index { |text, index| puts "  #{index + 1}. #{text}" }
note("最初に失敗するテストを書き、次に実装する流れで進める")

# ------------------------------------------------------------
# 3) Ruby構文: 述語メソッドと例外期待
# ------------------------------------------------------------
section("3. Ruby構文: 述語メソッドと例外期待")
# なぜこれを学ぶのか:
# テストコードは真偽判定と例外検証の記述が多く、Ruby 慣習を理解していると読みやすくなります。
#
# 用語解説:
# - **述語メソッド**: `?` で終わり、真偽値を返すメソッド
#
# このサンプルで確認すること:
# - 述語メソッドの命名意図を理解する
# - 例外発生を確認する書き方をイメージできる

def valid_status?(status)
  %w[todo doing done].include?(status)
end

result("valid_status?('todo')", valid_status?("todo"))
result("valid_status?('x')", valid_status?("x"))
expected("valid_status?('todo')", true)

begin
  raise ArgumentError, "invalid status"
rescue ArgumentError => e
  puts "例外ハンドリング例: #{e.class} / #{e.message}"
end

# ------------------------------------------------------------
# 4) セキュリティの拡張チェックリスト
# ------------------------------------------------------------
section("4. セキュリティの拡張チェックリスト")
# なぜこれを学ぶのか:
# Rails のデフォルト防御だけでは、業務固有の権限漏れや入力不備は防げません。
# チェック項目を固定すると、レビュー漏れを防止できます。
#
# このサンプルで確認すること:
# - 最低限確認する防御項目を一覧化できる
security_checks = [
  "認可漏れ: /admin を一般ユーザーが見られないか",
  "Strong Parameters: 許可していない属性が更新されないか",
  "XSS: ユーザー入力を安全に表示しているか",
  "CSRF: フォーム送信にトークンが含まれるか",
  "session fixation: ログイン成功時に reset_session を呼ぶか",
  "HTTP Security Headers: CSP / HSTS / X-Frame-Options を設定したか",
  "依存関係脆弱性: bundler-audit / Brakeman で High=0 を維持しているか",
  "ファイルアップロード: content type / サイズ上限を制限しているか"
]
security_checks.each { |item| bullet(item) }

def session_fixation_safe?(before_session_id, after_session_id)
  before_session_id != after_session_id
end

result("session_fixation_safe?('abc', 'xyz')", session_fixation_safe?("abc", "xyz"))
expected("session_fixation_safe?('abc', 'xyz')", true)

# ------------------------------------------------------------
# 5) キャッシュの考え方
# ------------------------------------------------------------
section("5. キャッシュの考え方")
# なぜこれを学ぶのか:
# キャッシュは高速化に効きますが、無効化設計を誤ると古い画面を返します。
# 「どのキーでいつ無効化するか」を先に定義する必要があります。
#
# 用語解説:
# - **cache key**: キャッシュデータを識別するキー
# - **fragment caching**: 画面の一部だけをキャッシュする手法
#
# このサンプルで確認すること:
# - key の変更が再描画トリガーになることを理解する
cache_store = {}

def fetch_fragment(store, key)
  if store.key?(key)
    "[cache hit] #{store[key]}"
  else
    rendered = "Rendered at #{Time.now.to_i}"
    store[key] = rendered
    "[cache miss] #{rendered}"
  end
end

puts fetch_fragment(cache_store, "tasks/1-v1")
puts fetch_fragment(cache_store, "tasks/1-v1")
puts fetch_fragment(cache_store, "tasks/1-v2")
note("Railsでは cache key に updated_at などを含め、更新時に無効化する")

# ------------------------------------------------------------
# 6) Action Cableの品質観点
# ------------------------------------------------------------
section("6. Action Cableの品質観点")
# なぜこれを学ぶのか:
# リアルタイム配信は便利ですが、認可漏れがあると情報漏洩に直結します。
# 接続時と配信時の両方で制御を入れる必要があります。
#
# このサンプルで確認すること:
# - subscribe 時に認可判定を行う重要性を理解する
class CommentsChannel
  def subscribed(project_id, current_user:)
    raise "Forbidden" unless current_user[:project_ids].include?(project_id)

    puts "[subscribe] stream_from project_#{project_id}_comments"
  end

  def broadcast(comment)
    puts "[broadcast] #{comment[:author]}: #{comment[:body]}"
  end
end

channel = CommentsChannel.new
member = { id: 1, project_ids: [1, 2] }
channel.subscribed(1, current_user: member)
channel.broadcast(author: "alice", body: "リアルタイム通知")
note("Cableは接続時認可を必須にし、購読範囲を最小化する")

# ------------------------------------------------------------
# 7) N+1の観測と修正（概念）
# ------------------------------------------------------------
section("7. N+1の観測と修正（概念）")
# なぜこれを学ぶのか:
# N+1 はローカルでは見えにくく、本番データ量で急に遅くなります。
# 監視と修正手順を先に決めておくと、性能劣化の再発を防げます。
#
# このサンプルで確認すること:
# - includes/preload/eager_load を使う場面を理解する
puts <<~TEXT
  N+1 とは:
    親一覧1回 + 子取得N回のクエリが発行される問題

  修正の基本:
    includes / preload / eager_load を使って先読みする

  例:
    Task.includes(:project).each { |task| task.project.name }
TEXT

# ------------------------------------------------------------
# 8) 合格判定の基準
# ------------------------------------------------------------
section("8. 合格判定の基準")
# このセクションで確認すること:
# - 今の品質水準を数値で判定する
criteria = [
  "model/request/system test を各3本以上",
  "job test を3本以上",
  "Brakeman High 0件",
  "N+1検知 0件",
  "session fixation 対策テスト 1本以上"
]
criteria.each { |item| bullet(item) }

# ------------------------------------------------------------
# 9) 次の実務アクション（TeamBoard）
# ------------------------------------------------------------
section("9. 次の実務アクション（TeamBoard）")
# このセクションで確認すること:
# - テスト・防御・性能の改善を同じ週で回す
note("if 新規機能を追加した then model/request/system のいずれかに必ずテストを追加する")
note("if 認可判定を追加した then 一般ユーザー拒否の request test を同時に書く")
note("if ログイン処理を変更した then session fixation 対策テストを再実行する")
note("if 画面が遅い then SQLログでN+1を確認し includes を適用する")
note("if キャッシュを追加した then key設計と無効化条件をコメントで明記する")

puts "\n完了: Week11-16 の品質強化マップを学習しました。"
