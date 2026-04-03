# frozen_string_literal: true

require_relative "../common/output_helper"
extend LearnOutputHelper

# ------------------------------------------------------------
# 0) Week5-10: 実用機能（認証 / Mailer / Job / API）
# ------------------------------------------------------------
section("Week5-10: 実用機能（認証 / Mailer / Job / API）")
# なぜこれを学ぶのか:
# CRUD だけでは実務要件を満たせません。
# ログイン、権限制御、通知、非同期処理、API分離を入れて初めて運用可能な構成になります。
#
# Rails の設計思想:
# Rails は責務ごとに層を分け、標準コンポーネントを連携させる設計です。
# Controller で全部処理せず、Auth / Mailer / Job / API に分離すると変更コストが下がります。
#
# 用語解説:
# - **認証 (authentication)**: 利用者が誰かを特定する処理
# - **認可 (authorization)**: その利用者が何を実行できるかを判定する処理
# - **非同期処理**: リクエストと分離して後で実行する処理
#
# このセクションで確認すること:
# - 認証と認可の違いを説明できる
# - Mailer と Job の責務分離を説明できる
puts <<~TEXT
  ここは Rails 実務で最も使用頻度が高い領域です。
  学習順は「認証 -> 認可 -> 通知 -> 非同期 -> API分離」の順で進めます。
TEXT

# ------------------------------------------------------------
# 1) 公式一次情報
# ------------------------------------------------------------
section("1. 公式一次情報")
# なぜこれを学ぶのか:
# 認証・ジョブ・API は実装方針が分かれやすいため、公式の前提を先に固定します。
[
  "https://guides.rubyonrails.org/action_controller_overview.html",
  "https://guides.rubyonrails.org/security.html",
  "https://guides.rubyonrails.org/action_mailer_basics.html",
  "https://guides.rubyonrails.org/active_job_basics.html",
  "https://guides.rubyonrails.org/api_app.html",
  "https://guides.rubyonrails.org/action_cable_overview.html"
].each { |url| doc(url) }

# ------------------------------------------------------------
# 2) 認証の最小モデル（authentication）
# ------------------------------------------------------------
section("2. 認証の最小モデル（authentication）")
# なぜこれを学ぶのか:
# 「誰が操作したか」を特定できないと、監査ログも認可判定も成立しません。
#
# Rails の設計思想:
# 認証は `session` と `current_user` を中心に構成し、全リクエストで再利用します。
# ログイン成功時に `reset_session` を呼ぶのは session fixation 対策です。
#
# このサンプルで確認すること:
# - 認証結果を session に保存する流れを追える
# - reset_session の必要性を理解する
User = Struct.new(:id, :email, :password_digest, :admin, keyword_init: true)
Session = Struct.new(:user_id, keyword_init: true)

USERS = [
  User.new(id: 1, email: "alice@example.com", password_digest: "digest1", admin: false),
  User.new(id: 2, email: "admin@example.com", password_digest: "digest2", admin: true)
].freeze

def authenticate(email)
  USERS.find { |user| user.email == email }
end

def reset_session!(session_obj)
  session_obj.user_id = nil
end

session = Session.new(user_id: nil)
user = authenticate("alice@example.com")
session.user_id = user&.id
result("session.user_id", session.user_id)
expected("session.user_id", 1)

reset_session!(session)
session.user_id = user&.id
result("session.user_id(after reset_session)", session.user_id)
note("Railsでは通常 session[:user_id] に保存し、ログイン直後に reset_session を呼ぶ")

# ------------------------------------------------------------
# 3) 権限（authorization）
# ------------------------------------------------------------
section("3. 権限（authorization）")
# なぜこれを学ぶのか:
# 認証だけでは「ログイン済みなら何でも可能」になります。
# 画面ごと・操作ごとに許可条件を分離しないと権限漏れが起きます。
#
# 用語解説:
# - **Forbidden**: 認証済みだが操作権限がない状態（HTTP 403 相当）
#
# このサンプルで確認すること:
# - 一般ユーザーを拒否し、管理者のみ許可する分岐を実装できる

def require_admin!(current_user)
  raise "Forbidden" unless current_user&.admin
end

begin
  require_admin!(user)
rescue RuntimeError => e
  puts "一般ユーザーが /admin にアクセス -> #{e.message}"
end

admin_user = authenticate("admin@example.com")
require_admin!(admin_user)
puts "管理者アクセスは許可"

# ------------------------------------------------------------
# 4) Mailerの責務
# ------------------------------------------------------------
section("4. Mailerの責務")
# なぜこれを学ぶのか:
# メール本文生成を Controller に書くと、画面処理と通知処理が密結合になります。
# Mailer に分離すると、通知テンプレートを独立して保守できます。
#
# このサンプルで確認すること:
# - Mailer が「本文を作る責務」を担うことを理解する
# - 送信トリガーは Job 側へ渡す前提を理解する
class TaskMailer
  def self.deadline_notice(task, to:)
    {
      to: to,
      subject: "[TeamBoard] 期限が近いタスクがあります",
      body: "Task ##{task[:id]} #{task[:title]} の期限が近づいています。"
    }
  end
end

task = { id: 10, title: "Create release note", due_on: "2026-04-10" }
mail = TaskMailer.deadline_notice(task, to: "alice@example.com")
result("mailer.subject", mail[:subject])
result("mailer.to", mail[:to])
expected("mailer.to", "alice@example.com")
note("Rails本体では `deliver_later` で Active Job に渡す構成が基本")

# ------------------------------------------------------------
# 5) Active Jobの責務
# ------------------------------------------------------------
section("5. Active Jobの責務")
# なぜこれを学ぶのか:
# 重い処理をリクエスト内で実行すると、画面応答が遅延し、タイムアウトや再送信が増えます。
# Job に切り出すと、再実行・リトライ・監視を標準化できます。
#
# Rails の設計思想:
# 書き込み直後のジョブ投入は `enqueue_after_transaction_commit` を前提にし、
# 未コミットデータ参照を防ぎます。
#
# 用語解説:
# - **idempotency（冪等性）**: 同じ処理を複数回実行しても結果が壊れない性質
#
# このサンプルで確認すること:
# - 同じジョブを重複投入しない仕組みを理解する
# - enqueue と perform の役割を区別できる
ENQUEUE_AFTER_TRANSACTION_COMMIT = true

class NotifyDeadlineJob
  @enqueued_job_keys = {}

  class << self
    attr_reader :enqueued_job_keys
  end

  def self.perform_later(task_id)
    idempotency_key = "notify-deadline-#{task_id}"
    return puts("[skip] duplicated job key=#{idempotency_key}") if enqueued_job_keys[idempotency_key]

    enqueued_job_keys[idempotency_key] = true
    puts "[enqueue] NotifyDeadlineJob task_id=#{task_id}"
  end

  def self.perform_now(task_id)
    puts "[perform] メール送信処理 task_id=#{task_id}"
  end
end

NotifyDeadlineJob.perform_later(10)
NotifyDeadlineJob.perform_later(10)
result("enqueue_after_transaction_commit", ENQUEUE_AFTER_TRANSACTION_COMMIT)
expected("enqueue_after_transaction_commit", true)
note("controllerで重い処理を直接実行せず、Jobへ委譲する")

# ------------------------------------------------------------
# 6) APIとHTMLを分離する
# ------------------------------------------------------------
section("6. APIとHTMLを分離する")
# なぜこれを学ぶのか:
# HTML と JSON は変更速度も利用者も異なります。
# 1つの action に両責務を詰め込むと、条件分岐が増えて保守が難しくなります。
#
# 用語解説:
# - **Strong Parameters**: 更新可能な属性を明示的に許可する仕組み
#
# このサンプルで確認すること:
# - API 用 Controller と HTML 用 Controller を分離する意味を理解する
class ApiTasksController
  def index(tasks)
    json = tasks.map { |task_row| { id: task_row[:id], title: task_row[:title], status: task_row[:status] } }
    puts "[JSON] #{json}"
  end

  def create(params)
    permitted = task_params(params)
    puts "[JSON create] #{permitted}"
  end

  private

  def task_params(params)
    # Strong Parameters の最小イメージ。
    { title: params[:title], status: params[:status] }
  end
end

class HtmlTasksController
  def index(tasks)
    puts "[HTML] tasks/index"
    tasks.each { |task_row| puts "  - #{task_row[:title]} (#{task_row[:status]})" }
  end
end

sample_tasks = [{ id: 1, title: "Setup CI", status: "todo" }]
ApiTasksController.new.index(sample_tasks)
HtmlTasksController.new.index(sample_tasks)
ApiTasksController.new.create(title: "Ship API", status: "todo", admin: true)
note("同一 action でHTML/JSONを無理に両立するより controller 分離の方が安全")

# ------------------------------------------------------------
# 7) Rails特有構文の補足
# ------------------------------------------------------------
section("7. Rails特有構文の補足")
# このセクションで確認すること:
# - 実務コードの DSL を意味付きで読める
bullet("before_action :require_login ... action前に共通フィルタを実行")
bullet("has_secure_password ... bcrypt前提の認証補助を提供")
bullet("deliver_later ... メール送信をJobキューへ渡す")
bullet("respond_to ... レスポンス形式ごとに分岐する")
bullet("params.require(...).permit(...) ... 更新可能属性を明示する")

# ------------------------------------------------------------
# 8) 次の実務アクション（TeamBoard）
# ------------------------------------------------------------
section("8. 次の実務アクション（TeamBoard）")
# このセクションで確認すること:
# - 機能追加時に責務境界を維持する
note("if ログイン機能を追加する then ログイン成功時に reset_session を呼ぶ")
note("if 管理者画面を作る then require_admin! 相当の認可を request test で検証する")
note("if 通知メールを実装する then 本文生成はMailer、送信タイミングはJobへ分離する")
note("if ジョブを投入する then idempotency key を実装し重複実行を抑止する")
note("if APIを追加する then HTML向けControllerと分離し、Strong Parametersを専用メソッド化する")

puts "\n完了: Week5-10 の実務機能マップを学習しました。"
