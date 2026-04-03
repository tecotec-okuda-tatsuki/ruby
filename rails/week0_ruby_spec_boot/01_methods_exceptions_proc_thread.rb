# frozen_string_literal: true

require_relative "../common/output_helper"
extend LearnOutputHelper

# ------------------------------------------------------------
# 0) Ruby仕様ブート（Rails前14日）
# ------------------------------------------------------------
section("Ruby仕様ブート（Rails前14日）")
# なぜこれを学ぶのか:
# Rails は Ruby の DSL で書かれているため、Ruby 基礎が曖昧だと Rails のコードが読めません。
# 最初に Ruby の頻出仕様を固めると、Rails 本体の学習が加速します。
#
# Ruby の設計思想:
# Ruby は「書く人より読む人」を優先し、意図を短く表現できる文法を多く持ちます。
# その結果、Rails はメソッド呼び出しを組み合わせた DSL を中心に設計されています。
#
# このセクションで確認すること:
# - Rails を読む前提となる Ruby 構文を復習する
# - 後続の Week で出る記法を先に体験する
puts <<~TEXT
  このファイルは、Rails学習に入る前の Ruby 仕様整理です。
  ここで扱う要素は、以降の Rails コードにそのまま出現します。
TEXT

# ------------------------------------------------------------
# 1) 公式一次情報
# ------------------------------------------------------------
section("1. 公式一次情報")
# なぜこれを学ぶのか:
# Ruby 構文は誤解が起きやすいため、一次情報の定義に戻れる状態を作ります。
#
# このセクションで確認すること:
# - 引数、例外、Proc、Thread の公式仕様を確認できる
[
  "https://docs.ruby-lang.org/en/3.3/syntax/methods_rdoc.html",
  "https://docs.ruby-lang.org/en/3.3/exceptions_md.html",
  "https://docs.ruby-lang.org/en/3.3/Proc.html",
  "https://docs.ruby-lang.org/en/3.3/Thread.html",
  "https://docs.ruby-lang.org/en/3.3/Queue.html"
].each { |url| doc(url) }

# ------------------------------------------------------------
# 2) キーワード引数 / ブロック引数 / 引数委譲
# ------------------------------------------------------------
section("2. キーワード引数 / ブロック引数 / 引数委譲")
# なぜこれを学ぶのか:
# Rails の API はキーワード引数とブロックを多用します。
# 例: `validates`, `scope`, `form_with`, `before_action`。
#
# 用語解説:
# - **キーワード引数**: `status:` のように名前付きで渡す引数
# - **ブロック引数 (&block)**: 呼び出し側から処理を受け取る仕組み
# - **引数委譲**: 受け取った引数一式を別メソッドへそのまま渡す書き方
#
# このサンプルで確認すること:
# - キーワード引数・可変長キーワード引数・ブロックを同時に扱える
# - 引数委譲で安全にラッパーメソッドを作れる

def build_payload(status:, priority: "normal", **meta, &block)
  # `meta` は予期しない追加オプションを受ける受け皿。
  payload = { status: status, priority: priority, meta: meta }

  # block が渡された場合のみ実行する。
  payload[:computed] = block.call(payload) if block
  payload
end

payload = build_payload(status: "todo", team: "core") { |p| "#{p[:status]}:#{p[:priority]}" }
result("payload[:computed]", payload[:computed])
expected("payload[:computed]", "todo:normal")

# Ruby 2.6 以前でも動くよう、明示的な引数委譲で書く。
def passthrough(*args, **kwargs, &block)
  build_payload(*args, **kwargs, &block)
end

result("passthrough(status: 'done')[:status]", passthrough(status: "done")[:status])
expected("passthrough(status: 'done')[:status]", "done")

# ------------------------------------------------------------
# 3) 例外制御（rescue/ensure）
# ------------------------------------------------------------
section("3. 例外制御（rescue/ensure）")
# なぜこれを学ぶのか:
# 例外を握り潰すと、障害原因が追跡できなくなります。
# rescue と ensure の役割を分けると、復旧処理と後始末を整理できます。
#
# 用語解説:
# - **例外（Exception）**: 期待外の状態を表すオブジェクト
# - **rescue**: 例外発生時の回復処理
# - **ensure**: 成功・失敗にかかわらず必ず実行する後始末
#
# このサンプルで確認すること:
# - 変換失敗を rescue で回復できる
# - ensure が常に実行される

def risky_parse(value)
  Integer(value)
rescue ArgumentError
  -1
ensure
  puts "[ensure] parse attempt finished"
end

result("risky_parse('10')", risky_parse("10"))
result("risky_parse('x')", risky_parse("x"))
expected("risky_parse('x')", -1)

# ------------------------------------------------------------
# 4) Proc と lambda の違い
# ------------------------------------------------------------
section("4. Proc と lambda の違い")
# なぜこれを学ぶのか:
# Rails の callback や scope は lambda で書く場面が多いです。
# Proc と lambda の差を知らないと、引数エラーや return の挙動で混乱します。
#
# 用語解説:
# - **arity**: メソッドや Proc が受け取る引数個数の制約
# - **lambda**: メソッドに近い厳密な呼び出し規則を持つ Proc
#
# このサンプルで確認すること:
# - Proc は引数個数に寛容
# - lambda は引数個数に厳密
normal_proc = Proc.new { |x, y| [x, y] }
strict_lambda = ->(x, y) { [x, y] }

result("normal_proc.call(1)", normal_proc.call(1).inspect)
begin
  strict_lambda.call(1)
rescue ArgumentError => e
  puts "lambda は arity が厳密 -> #{e.message}"
end

# ------------------------------------------------------------
# 5) Thread / Mutex / Queue の最小例
# ------------------------------------------------------------
section("5. Thread / Mutex / Queue の最小例")
# なぜこれを学ぶのか:
# Rails 本体でも、ジョブ実行や I/O 待ちで並行実行の知識が必要になります。
# 共有データをそのまま書き換えると競合が起きるため、同期制御を理解します。
#
# 用語解説:
# - **Thread**: 並行に処理を進める実行単位
# - **Mutex**: 同時更新を防ぐロック機構
# - **Queue**: スレッド間で安全にデータ受け渡しを行うキュー
#
# このサンプルで確認すること:
# - Mutex がないと壊れる処理を、Mutex で安全にできる
# - Queue が FIFO で値を取り出す
mutex = Mutex.new
counter = 0
workers = 2.times.map do
  Thread.new do
    100.times do
      mutex.synchronize { counter += 1 }
    end
  end
end
workers.each(&:join)
result("counter", counter)
expected("counter", 200)

queue = Queue.new
queue << "job-1"
queue << "job-2"
result("queue.pop", queue.pop)
expected("queue.pop", "job-1")

# ------------------------------------------------------------
# 6) 次の実務アクション
# ------------------------------------------------------------
section("6. 次の実務アクション")
# このセクションで確認すること:
# - 今日の理解を TeamBoard 実装に転用する
note("if メソッド定義で迷う then まずキーワード引数で意味を明示して定義する")
note("if 失敗時の動作が曖昧 then rescue と ensure を分けて書き、ログ出力を残す")
note("if callbackやscopeを書く then Procではなくlambdaを優先し、引数ミスを早期検知する")
note("if 並行処理で共有変数を扱う then MutexかQueueで同期してから書き換える")

puts "\n完了: Ruby仕様ブートの導入を学習しました。"
