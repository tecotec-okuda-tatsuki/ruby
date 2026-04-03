# frozen_string_literal: true

require_relative "../common/output_helper"
extend LearnOutputHelper

# ------------------------------------------------------------
# 0) Week1-4: MVC / REST / Routing / Active Record の土台
# ------------------------------------------------------------
section("Week1-4: MVC / REST / Routing / Active Record の土台")
# なぜこれを学ぶのか:
# Rails 初学者がつまずく最大要因は、機能名より先に責務の境界を理解していないことです。
# MVC と REST の骨格を先に固定すると、後続機能を追加しても設計が崩れにくくなります。
#
# Rails の設計思想:
# Rails は「責務分離」と「規約による接続」を前提にしています。
# URL、Controller、Model、View の役割を固定すると、チーム開発で変更点を局所化できます。
#
# 用語解説:
# - **MVC**: Model / View / Controller の責務分離アーキテクチャ
# - **REST**: URL + HTTP メソッドで操作を表現する設計原則
# - **Routing**: リクエストをどの Controller#action に渡すか定義する仕組み
#
# このセクションで確認すること:
# - Router -> Controller -> Model -> View の流れを説明できる
# - REST 7アクションの責務を区別できる
puts <<~TEXT
  このサンプルは「Rails最初の4週間」で使う概念を、Rubyだけで再現します。
  フレームワーク本体を隠し、責務の流れだけを見える化する構成です。
TEXT

# ------------------------------------------------------------
# 1) 公式一次情報
# ------------------------------------------------------------
section("1. 公式一次情報")
# なぜこれを学ぶのか:
# Routing や Active Record は、二次情報ごとに書き方の癖が異なります。
# 公式の定義を基準にすると、コードレビュー時の判断が揃います。
[
  "https://guides.rubyonrails.org/routing.html",
  "https://guides.rubyonrails.org/action_controller_overview.html",
  "https://guides.rubyonrails.org/layouts_and_rendering.html",
  "https://guides.rubyonrails.org/active_record_basics.html",
  "https://guides.rubyonrails.org/active_record_migrations.html",
  "https://guides.rubyonrails.org/active_record_querying.html"
].each { |url| doc(url) }

# ------------------------------------------------------------
# 2) RESTルーティングの感覚
# ------------------------------------------------------------
section("2. RESTルーティングの感覚")
# なぜこれを学ぶのか:
# REST の命名規約を守ると、URLを見るだけで処理意図を推測できます。
# 結果として、フロントエンド・バックエンド・QA の会話コストが下がります。
#
# 用語解説:
# - **resources**: REST 7アクションを一括生成する routes DSL
# - **action**: Controller 内の1つの処理単位（index, show など）
#
# このサンプルで確認すること:
# - HTTP メソッド + URL + action の対応を読み取れる
# - `resources :projects` が何を展開するか理解できる
REST_ROUTES = [
  ["GET", "/projects", "projects#index"],
  ["GET", "/projects/new", "projects#new"],
  ["POST", "/projects", "projects#create"],
  ["GET", "/projects/:id", "projects#show"],
  ["GET", "/projects/:id/edit", "projects#edit"],
  ["PATCH", "/projects/:id", "projects#update"],
  ["DELETE", "/projects/:id", "projects#destroy"]
].freeze

REST_ROUTES.each { |http_method, path, target| puts "  #{http_method.ljust(6)} #{path.ljust(20)} -> #{target}" }
note("`resources :projects` は上の7本をまとめて生成する")

# ------------------------------------------------------------
# 3) Ruby構文: シンボル・Hash・キーワード引数
# ------------------------------------------------------------
section("3. Ruby構文: シンボル・Hash・キーワード引数")
# なぜこれを学ぶのか:
# Rails の `params`、`where`、`render` は Hash とキーワード引数で構成されています。
# ここを読めないと Controller と Model のコードが追えません。
#
# 用語解説:
# - **シンボル**: 変更されない識別子（例: `:id`）
# - **params**: リクエストから受け取る入力値の入れ物
#
# このサンプルで確認すること:
# - Hash のキーアクセスを理解する
# - キーワード引数で条件を明示する意図を理解する
params = { id: 42, status: "todo" }
result("params[:id]", params[:id])
result("params[:status]", params[:status])
expected("params[:id]", 42)

# `status:` は必須、`priority:` は任意として定義する。
def build_query(status:, priority: nil)
  query = { status: status }
  query[:priority] = priority if priority
  query
end

result("build_query(status: 'todo')", build_query(status: "todo").inspect)
result("build_query(status: 'done', priority: 'high')", build_query(status: "done", priority: "high").inspect)

# ------------------------------------------------------------
# 4) migration設計（制約を先に作る）
# ------------------------------------------------------------
section("4. migration設計（制約を先に作る）")
# なぜこれを学ぶのか:
# アプリ側の validation だけでは、別経路（バッチ・SQL直実行）から不正データが入ります。
# DB 制約を migration に書くと、システム全体で整合性を守れます。
#
# 用語解説:
# - **foreign key**: 参照先テーブルの存在を保証する制約
# - **index**: 検索を高速化するデータ構造
# - **null: false**: 空値を禁止する制約
#
# このサンプルで確認すること:
# - migration レビュー時に必ず見る項目を固定する
puts <<~TEXT
  migrationで最低限確認する項目:
    - t.references :project, null: false, foreign_key: true
    - add_index :tasks, [:project_id, :status]
    - 必須列に null: false を付ける

  PRレビューでは db/schema.rb の差分で制約追加を確認する。
TEXT

# ------------------------------------------------------------
# 5) Model層の疑似再現（Active Recordの雰囲気）
# ------------------------------------------------------------
section("5. Model層の疑似再現（Active Recordの雰囲気）")
# なぜこれを学ぶのか:
# ビジネスルールを Controller に書くと、画面が増えるたびに同じ条件分岐が複製されます。
# Model に寄せると、再利用とテストが容易になります。
#
# Rails の設計思想:
# Active Record は「データ + 振る舞い」を同じモデルに持たせる設計です。
# `create!` / `where` / `order` の責務を分けることで可読性を維持します。
#
# このサンプルで確認すること:
# - validation 相当のチェックを Model 側に置く
# - フィルタ・並び替えを Model メソッドで表現する
class Task
  attr_reader :id, :title, :status, :project_id

  @@records = []
  @@next_id = 1

  def initialize(title:, status:, project_id:)
    @id = @@next_id
    @@next_id += 1
    @title = title
    @status = status
    @project_id = project_id
  end

  def self.create!(title:, status:, project_id:)
    raise ArgumentError, "title is required" if title.nil? || title.strip.empty?
    raise ArgumentError, "status must be todo/done" unless %w[todo done].include?(status)

    task = new(title: title, status: status, project_id: project_id)
    @@records << task
    task
  end

  def self.where(filters = {})
    @@records.select do |record|
      filters.all? { |key, value| record.public_send(key) == value }
    end
  end

  def self.order_by_title(records)
    records.sort_by(&:title)
  end
end

Task.create!(title: "Set up routes", status: "todo", project_id: 1)
Task.create!(title: "Write tests", status: "done", project_id: 1)
Task.create!(title: "Add comments", status: "todo", project_id: 2)

todo_in_project_1 = Task.where(status: "todo", project_id: 1)
result("Task.where(status: 'todo', project_id: 1).size", todo_in_project_1.size)
result("Task.order_by_title(...).first.title", Task.order_by_title(todo_in_project_1).first.title)
expected("Task.where(...).size", 1)

# ------------------------------------------------------------
# 6) transaction と楽観ロック（競合更新の基本）
# ------------------------------------------------------------
section("6. transaction と楽観ロック（競合更新の基本）")
# なぜこれを学ぶのか:
# 同時編集がある画面で対策をしないと、後から保存した内容で先の変更が消えます。
# 楽観ロックで衝突を検知し、ユーザーへ再入力を促す必要があります。
#
# 用語解説:
# - **transaction**: 複数更新をまとめて成功/失敗させる単位
# - **楽観ロック**: `lock_version` で更新競合を検出する方式
#
# このサンプルで確認すること:
# - lock_version 不一致で例外を出せる
# - 競合時に更新を止める必要性を理解する
TaskRow = Struct.new(:id, :title, :lock_version, keyword_init: true)

def update_task_with_lock!(task, incoming_lock_version, new_title)
  raise "StaleObjectError" if task.lock_version != incoming_lock_version

  # 実際の Rails では transaction ブロック内で関連更新も同時に行う。
  task.title = new_title
  task.lock_version += 1
  task
end

locked_task = TaskRow.new(id: 1, title: "Setup CI", lock_version: 2)
updated = update_task_with_lock!(locked_task, 2, "Setup CI pipeline")
result("updated.lock_version", updated.lock_version)
expected("updated.lock_version", 3)

begin
  update_task_with_lock!(locked_task, 2, "Old browser tab overwrite")
rescue RuntimeError => e
  puts "競合更新を検知 -> #{e.message}"
end

# ------------------------------------------------------------
# 7) Controller / View 層の疑似再現
# ------------------------------------------------------------
section("7. Controller / View 層の疑似再現")
# なぜこれを学ぶのか:
# Controller に表示処理まで書くと、画面変更のたびに業務ロジックまで壊れます。
# Controller は調停、View は表示に分けると変更範囲を限定できます。
#
# このサンプルで確認すること:
# - 成功時は redirect、失敗時は render を使い分ける
# - Controller が入力を受けて Model を呼ぶ流れを追える
class TasksController
  def index(params)
    scoped = Task.where(project_id: params[:project_id])
    render_index(scoped)
  end

  def create(params)
    Task.create!(title: params[:title], status: params[:status], project_id: params[:project_id])
    redirect_to("/projects/#{params[:project_id]}/tasks")
  rescue ArgumentError => e
    render_error("保存失敗: #{e.message}")
  end

  private

  def render_index(tasks)
    puts "[render] tasks/index"
    tasks.each { |task| puts "  - ##{task.id} #{task.title} (#{task.status})" }
  end

  def redirect_to(path)
    puts "[redirect_to] #{path}"
  end

  def render_error(message)
    puts "[render] tasks/new"
    puts "  error: #{message}"
  end
end

controller = TasksController.new
controller.index(project_id: 1)
controller.create(project_id: 1, title: "", status: "todo")
controller.create(project_id: 1, title: "Refactor", status: "todo")

# ------------------------------------------------------------
# 8) render と redirect の違い（最重要）
# ------------------------------------------------------------
section("8. render と redirect の違い（最重要）")
# なぜこれを学ぶのか:
# 保存処理まわりのバグ（再送信、URL不整合、二重作成）の多くは使い分けミスで発生します。
#
# このサンプルで確認すること:
# - 保存失敗時と成功時で選択が逆になる理由を説明できる
bullet("render: 同じリクエスト内でテンプレートを描画する。URLは変わらない")
bullet("redirect_to: 3xx を返し、ブラウザへ再リクエストを指示する。URLが変わる")
bullet("保存失敗時: 入力値とエラー表示を維持したいので render")
bullet("保存成功時: 二重送信を防ぐため redirect_to（PRGパターン）")

# ------------------------------------------------------------
# 9) 次の実務アクション（TeamBoard）
# ------------------------------------------------------------
section("9. 次の実務アクション（TeamBoard）")
# このセクションで確認すること:
# - 学習内容を TeamBoard に即時反映する
note("if ルート設計で迷う then 先に resources でREST 7アクションを定義してから個別調整する")
note("if DB列を追加する then migrationに null制約・外部キー・index を同時に書く")
note("if 更新競合が起きうる画面を作る then lock_version を追加して競合テストを作る")
note("if create/updateで画面遷移が不自然 then render/redirect の使い分けをログで確認する")

puts "\n完了: Week1-4 の基礎地図を学習しました。"
