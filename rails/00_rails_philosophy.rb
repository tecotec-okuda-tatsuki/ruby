# frozen_string_literal: true

require_relative "common/output_helper"
extend LearnOutputHelper

# ------------------------------------------------------------
# 0) Railsは何を目指して設計されたフレームワークか
# ------------------------------------------------------------
section("0. Railsは何を目指して設計されたフレームワークか")
# なぜこれを学ぶのか:
# Rails は機能の数が多いため、API だけを先に覚えると「いつ何を使うか」を判断できなくなります。
# 最初に思想を理解すると、コードの選択に一貫した理由を持てます。
#
# Rails の設計思想:
# Rails は「開発者が素早く作り、継続的に改善できること」を優先して設計されています。
# そのため、設定の自由度よりも、規約に沿った開発体験を重視します。
#
# 用語解説:
# - **Doctrine**: Rails の意思決定ルールをまとめた公式文書
# - **規約（Convention）**: プロジェクト全体で共有する命名・配置・書き方の標準
#
# このセクションで確認すること:
# - Rails が「何を解決するために作られたか」を説明できる
# - 機能名ではなく設計思想で判断する学習姿勢に切り替える
puts <<~TEXT
  このファイルは「Railsの文法」ではなく「Railsの判断基準」を学ぶ教材です。

  学習ゴール:
    1) Rails が何を優先する設計なのかを把握する
    2) 迷ったときに戻る判断軸を持つ
    3) 後続の Week ファイルを、暗記ではなく理由付きで読めるようにする
TEXT

# ------------------------------------------------------------
# 1) 公式一次情報
# ------------------------------------------------------------
section("1. 公式一次情報")
# なぜこれを学ぶのか:
# 二次情報は要約や省略が入るため、仕様の境界が曖昧になりやすいです。
# 実務で詰まった時に戻る先を固定しておくと、調査時間を短縮できます。
#
# このセクションで確認すること:
# - 迷ったときに参照する公式ページを手元に揃える
# - doctrine / guides / API docs の役割を分けて理解する
references = {
  "Rails Doctrine" => "https://rubyonrails.org/doctrine",
  "Getting Started with Rails" => "https://guides.rubyonrails.org/getting_started.html",
  "Rails Routing from the Outside In" => "https://guides.rubyonrails.org/routing.html",
  "Active Record Basics" => "https://guides.rubyonrails.org/active_record_basics.html",
  "Action Controller Overview" => "https://guides.rubyonrails.org/action_controller_overview.html",
  "Layouts and Rendering in Rails" => "https://guides.rubyonrails.org/layouts_and_rendering.html",
  "Testing Rails Applications" => "https://guides.rubyonrails.org/testing.html",
  "Securing Rails Applications" => "https://guides.rubyonrails.org/security.html",
  "Caching with Rails" => "https://guides.rubyonrails.org/caching_with_rails.html",
  "The Rails Initialization Process" => "https://guides.rubyonrails.org/initialization.html",
  "Autoloading and Reloading Constants (Zeitwerk)" => "https://guides.rubyonrails.org/autoloading_and_reloading_constants.html",
  "Active Support Instrumentation" => "https://guides.rubyonrails.org/active_support_instrumentation.html"
}
references.each { |label, url| puts "  - #{label}: #{url}" }

# ------------------------------------------------------------
# 2) Rails Doctrine を実装判断に翻訳する
# ------------------------------------------------------------
section("2. Rails Doctrine を実装判断に翻訳する")
# なぜこれを学ぶのか:
# Doctrine を英語の標語として覚えるだけでは、実装時に使えません。
# 「その原則が日々のコードでどう現れるか」まで落とし込む必要があります。
#
# Rails の設計思想:
# Rails は「自由に全部選ぶ」より「まず標準で組み立てる」を推奨します。
# これは機能不足ではなく、判断コストを削減するための設計です。
#
# 用語解説:
# - **CoC (Convention over Configuration)**: 個別設定より規約を優先する原則
# - **Omakase**: Rails 標準の選択を先に採用する方針
# - **Integrated systems**: 認証・ジョブ・メールなどがフレームワーク内で連携する設計
#
# このセクションで確認すること:
# - Doctrine の文言を実装行動に変換できる
# - チーム開発で「なぜその書き方を選んだか」を説明できる
principles = {
  "Optimize for programmer happiness" => "設定比較に時間を使わず、実装と検証の往復を速くする",
  "Convention over Configuration" => "命名規約に従い、個別設定ファイルを増やさない",
  "The menu is omakase" => "初期段階は標準機能で完結し、差し替えは要件発生後に行う",
  "No one paradigm" => "OOP・関数的スタイル・DSL を文脈に応じて使い分ける",
  "Exalt beautiful code" => "短さより、責務分離と読みやすさを優先する",
  "Provide sharp knives" => "危険だが強力な機能を提供し、使い手に判断を委ねる",
  "Value integrated systems" => "外部ライブラリを増やす前に Rails 統合機能を検討する",
  "Progress over stability" => "進化を受け入れ、古い実装を段階的に更新する",
  "Push up a big tent" => "多様な開発スタイルを許容し、入り口を広く保つ"
}
principles.each_with_index do |(name, action), index|
  puts "  #{index + 1}. #{name}"
  puts "     実装時の行動: #{action}"
end

note("最初の4週間は CoC / Omakase / Integrated systems の3つに集中すると理解しやすい")

# ------------------------------------------------------------
# 3) 初学者が最初に覚える5つの判断軸
# ------------------------------------------------------------
section("3. 初学者が最初に覚える5つの判断軸")
# なぜこれを学ぶのか:
# Doctrine の9項目を一度に扱うと情報量が多すぎて実装に結び付きません。
# 学習初期は、手を動かす頻度が高い5項目に絞ると再現性が上がります。
#
# このセクションで確認すること:
# - CRUD 実装で毎回使う判断軸を固定する
# - 「とりあえず動いた」から「理由付きで実装した」へ進める
axes = [
  {
    name: "CoC（規約優先）",
    reason: "命名規約を守ると自動接続が効くため、設定ファイルが減る",
    example: "Project モデル -> projects テーブル / ProjectsController -> app/views/projects/*"
  },
  {
    name: "Omakase（標準優先）",
    reason: "学習初期に道具選定を始めると、実装時間より比較時間が長くなる",
    example: "最初は scaffold や標準テスト構成を使い、要件が出てから差し替える"
  },
  {
    name: "Integrated systems（統合設計）",
    reason: "認証・メール・ジョブが分断されると、障害時の追跡が難しくなる",
    example: "Mailer は deliver_later で Job に渡し、同じログ基盤で観測する"
  },
  {
    name: "REST 中心",
    reason: "URL と HTTP メソッドの責務を固定すると、API と画面仕様が崩れにくい",
    example: "GET /projects, POST /projects, PATCH /projects/:id, DELETE /projects/:id"
  },
  {
    name: "Programmer happiness",
    reason: "実装者が迷わない設計は、レビュー速度と変更安全性に直結する",
    example: "routes -> controller -> view -> model の順で考え、判断順序を固定する"
  }
]

axes.each_with_index do |axis, index|
  puts "  #{index + 1}. #{axis[:name]}"
  puts "     なぜ採用するか: #{axis[:reason]}"
  puts "     具体例: #{axis[:example]}"
end

# ------------------------------------------------------------
# 4) Railsを読むための Ruby 思想
# ------------------------------------------------------------
section("4. Railsを読むための Ruby 思想")
# なぜこれを学ぶのか:
# Rails は Ruby の DSL を多用するため、Ruby の思想を知らないと「魔法」に見えます。
# 構文の意味が分かると、Rails コードを分解して読めるようになります。
#
# Ruby の設計思想:
# Ruby は「人間が読む時間」を重視し、記述量より可読性を優先します。
# Rails はこの性質を利用し、自然言語に近い DSL を構築しています。
#
# 用語解説:
# - **DSL**: 特定領域向けに読みやすく作った専用記法
# - **レシーバ**: メソッド呼び出しの対象オブジェクト
# - **ブロック**: メソッドに処理を渡す仕組み
#
# このセクションで確認すること:
# - Rails の DSL を「メソッド呼び出し」として読み解ける
# - Ruby 構文が Rails のどこで使われるかを把握する
bullet(":symbol ... Hash キーやオプション指定で使う識別子")
bullet("has_many :tasks ... DSL だが実体はメソッド呼び出し")
bullet("scope :recent, -> { order(created_at: :desc) } ... -> は lambda")
bullet("def call(status:, retry_on: nil, **opts, &block) ... キーワード引数とブロック")
bullet("def passthrough(...) ... 引数委譲（forwarding）")
bullet("begin/rescue/ensure ... 例外発生時の回復と後始末")
bullet("Thread/Mutex/Queue ... 並行処理で競合を防ぐ最小単位")

# ------------------------------------------------------------
# 5) なぜこの学習順序なのか
# ------------------------------------------------------------
section("5. なぜこの学習順序なのか")
# なぜこれを学ぶのか:
# Rails は層が厚いため、順序を逆にすると知識がつながらず挫折しやすくなります。
# 学習順を固定すると、毎週の新規概念を既存知識に接続できます。
#
# このセクションで確認すること:
# - 先に思想と骨格を固めてから周辺機能へ進む理由を説明できる
puts <<~TEXT
  推奨順序:
    思想
    -> MVC / REST / Routing / Active Record
    -> 認証 / Mailer / Job / API
    -> テスト / セキュリティ / キャッシュ / Cable
    -> 初期化 / Zeitwerk / 計測 / 運用

  この順序を採用する理由:
    - 思想を先に学ぶと、後続APIの判断が早くなる
    - MVC/REST を理解すると、機能追加時の責務分離が崩れにくい
    - 品質と内部仕様は、基礎機能があるほど効果を体感しやすい
TEXT

# ------------------------------------------------------------
# 6) このディレクトリの使い方
# ------------------------------------------------------------
section("6. このディレクトリの使い方")
# なぜこれを学ぶのか:
# 教材は読むだけでは定着しません。実行順と確認順を決めると理解が残ります。
#
# このセクションで確認すること:
# - 毎回同じ手順で学習を進める運用を作る
steps = [
  "00_rails_philosophy.rb を読んで判断軸を固定する",
  "week0_ruby_spec_boot で Ruby 構文の読解力を補強する",
  "week1_4 -> week5_10 -> week11_16 -> week17_24 の順で実行する",
  "各ファイル末尾の実務アクションを TeamBoard でそのまま再現する",
  "不明点は Guides -> API docs -> log -> source の順で調べる"
]
steps.each_with_index { |step, index| puts "  #{index + 1}. #{step}" }

puts "\n完了: Rails学習全体の判断軸をセットしました。"
