# 今後の検討課題と再開手順

- 基準日: 2026-09-06（Asia/Tokyo）
- 記録種別: Issue #38作成時点の作業中断snapshot（現在値ではない）
- 原記録: [GitHub Issue #38](https://github.com/kamoyouhei/mathematics/issues/38)
- 前回の中断記録: [GitHub Issue #36](https://github.com/kamoyouhei/mathematics/issues/36)

この文書は、Issue #38に記録した停止時点の状態、今後の検討課題、再開手順をリポジトリ内にも残すための引き継ぎ資料です。2026-09-06時点のsnapshotであり、変化する状態の正本ではありません。本書き込み後に変わり得るGitHub情報と選択結果は、再開時に必ず再確認します。

## 正本との対応

| 対象 | 正本・確認先 |
|---|---|
| 課題と状態 | [執筆バックログ](../BACKLOG.md) |
| 選択規則と実行履歴 | [`metadata/task-selection.json`](../metadata/task-selection.json) |
| 現在の選択結果 | [タスク選択台帳](../TASK_SELECTION.md) |
| 研究カードと再確認期限 | [`metadata/research-cards.json`](../metadata/research-cards.json) と [研究カード台帳](../RESEARCH_CARDS.md) |
| 中長期の経路 | [ロードマップ](../ROADMAP.md) |
| 出典と権利 | [出典台帳](../SOURCES.md)、[`metadata/rights.json`](../metadata/rights.json)、[権利台帳](../RIGHTS.md) |
| 自動実行時の作業契約 | [毎日実行する執筆タスクの仕様](DAILY_TASK.md) |
| 直近増分の実測 | [2026-09-06 APP-001-2 実行記録](runs/2026-09-06-APP-001-2.md) |

## 停止時点のGit状態

Issue #38を作成した時点のsnapshotは次の通りです。

- branch: `codex/daily-APP-001-2026-09-06-2`
- HEAD: `aa844699488591e0ac8c0a7f426b8fcc88121e32`
- upstream: `origin/codex/daily-APP-001-2026-09-06-2`
- local HEADとupstreamは一致していた。
- 未commit・未pushの変更はなく、作業ツリーはcleanだった。

この文書を取り込むcommitは上記snapshotより後になるため、再開時には新しいHEADとupstreamの一致を改めて確認します。

## GitHub上の現在地

- 最新の積み重ね型Draft PR: [PR #37「APP-001: 状態観測器と分離原理を追加」](https://github.com/kamoyouhei/mathematics/pull/37)
  - Issue #38作成時点ではOPEN、Draft、MERGEABLE、CLEANだった。
  - headは `codex/daily-APP-001-2026-09-06-2`、baseは `codex/daily-RES-010-2026-09-06-2` だった。
- 積み重ね基点: [Draft PR #35](https://github.com/kamoyouhei/mathematics/pull/35)
- 前回の中断・再開記録であるIssue #36は、再開後の作業完了時にcloseされた。
- PR #37にはIssue #38作成時点で自動checkの登録結果がなく、リポジトリ内の検証scriptによる結果をPR本文と実行記録へ残した。

積み重ね型Draft PRをreviewまたはmergeするときは、基点側から順に扱い、必要なら後続PRのbaseを更新します。自動mergeは行いません。

## 直近で完了した内容

APP-001の原子的増分として、[第37章](../book/37-最適化・情報・数理モデル.md)へ次を追加しました。

- 有限次元・実係数・連続時間LTI、既知入力、 $D=0$、正確な公称行列を仮定するfull-order Luenberger状態観測器。
- 推定誤差 $e=x-\hat x$ と誤差方程式 $\dot e=(A-LC)e$。
- 可観測性と可検出性、observer極配置。
- 可安定性・可検出性の下での推定状態feedbackと分離原理。
- 二重積分器の正例と、不可検出な不安定modeの反例。
- 外乱・観測雑音下の誤差式と、速いobserver極が無条件に良いわけではない境界。
- Kalman filter、system identification、固定gain observerの役割の区別。
- 独自演習133--140と全解答、独自SVG、固定検算8件。

詳しい仮定、出典、権利、検算、残作業は [2026-09-06 APP-001-2 実行記録](runs/2026-09-06-APP-001-2.md) とPR #37を参照します。

## 停止直前の検証結果

Issue #38作成前に実測した結果は次の通りです。

- 全体検証 `scripts/validate.ps1 -WarningsAsErrors`: 238 files、error 0、warning 0。
- 状態観測器の固定検算: 8/8件成功。
- 第37章の固定検算: 5 scripts、合計42 checks。
- coverage: MSC 63区分、教育段階30区分、47章。
- research cards: 63 profiles、6 runs、6 cards、66 fixtures。
- rights registry: unresolved 0。
- notation registry: 39 categories、425 symbols、1022 terms、57 exceptions。
- Markdownで句点直後にinline数式の開始delimiterが密着する箇所: 0件。
- 公開対象に認証token、個人用絶対path、個人emailらしい文字列: 0件。

これらは停止直前のsnapshotです。ファイル数と各台帳の件数を固定的な受入条件にはせず、再開後の正本から得た期待値と一致することを検証します。

## 次に検討する一件

停止時点の決定的タスク選択は `RES-010` でした。研究レーンの負債を解消する選択ですが、再開時にはtask-selection validatorを実行して現在値を再計算します。停止時点で期限到来カードは0件であり、研究カードの再確認だけが直ちに必須という意味ではありません。新しい研究成果を一件検証することも含め、次の候補から一つだけをreview可能な原子的増分として選びます。

- Matsumotoによる非平行重みの後続結果について、査読・正式刊行・訂正の有無とSato--Tate側の正確な全量化を再確認する。
- Yu Minによる局所Galois変形環の下流結果について、査読・正式刊行の有無を確認する。
- 局所Galois変形環について、非エタール群scheme、低次数、 $p$ 進Hodge条件付きの場合の境界を整理する。
- Galois表現・保型形式・数論幾何の別系統の主要成果を、一次資料と独立した位置付け資料から一件だけ検証する。

既存研究カードの再確認期限と担当は、 [執筆バックログ](../BACKLOG.md) と [`metadata/research-cards.json`](../metadata/research-cards.json) を正本とします。

スキームと層、局所環、無限Galois理論、局所体、Galoisコホモロジー、保型形式・保型表現・Langlands対応の体系的な前提教材は、研究成果カードへ詰め込まず、通常レーンの `UNI-024`、 `UNI-033`、 `UNI-035`、 `UNI-036`、 `UNI-038`、 `UNI-050` で並行して整備します。

## APP-001の継続課題

APP-001はsnapshot時点で `partial`、 `in-progress` でした。残作業は次の通りです。追加・変更された完全な現在値は、 [執筆バックログ](../BACKLOG.md) のAPP-001を正本とします。

- Kalman--Bucy filterと離散時間Kalman filter。
- system identification、励起条件、識別可能性、model検証。
- 未知入力observer、非線形observer、離散時間observer。
- 非線形・確率・robust・分散・PDE制御。
- FISTAのrestart・単調化・曲率を下げて試す変種、Douglas--Rachford法、ADMM、主双対分割法。
- 非凸非滑らか最適化、確率・robust・分散・半正定値・全域最適化。
- 待ち行列、在庫、scheduleの専門的な数理model。
- network情報理論、有限block長、量子情報。
- 暗号のsecurity reduction、protocol、格子暗号。
- 物理・生物・経済・二次元画像の専門体系と実data検証。

これらを一つの増分へ詰め込まず、仮定、保証、反例、検証可能な例が一つのPRでreviewできる大きさに分割します。

## 中長期の方向性

- 日本の小学1年生相当の数概念から最新研究まで、日本語で理解可能な依存順を維持する。
- 既存の学校教育順には拘束されず、定義、具体例、反例、証明、計算検証を理解しやすい順に接続する。
- 確立した教材と時点依存の研究成果を区別し、どちらも長期間待たせない作業選択規則を維持する。
- 時点依存の成果は、正式版、査読状態、訂正・撤回、仮定、未解決境界、再確認期限を研究カードで追跡する。
- 本文、演習、解答、図、出典、権利、coverage、notation、実行記録を同じ原子的増分で同期する。
- 分野地図だけで終えず、各分野を定義から演習まで学習可能な本文へ順次発展させる。
- coverage台帳は未着手領域を見失わないための索引であり、本書の完全性や全分野が同じ深さに達したことの証明とは扱わない。

## 再開チェックリスト

- [ ] 本文書、Issue #38、PR #37の最新状態を読む。
- [ ] 最初にdirty worktreeと未追跡fileを確認し、利用者の変更を破棄、stash、rebaseしない。
- [ ] `git status`、現在branch、HEAD、upstreamの一致を確認する。
- [ ] GitHub CLI認証とPRのbase・head・merge状態を確認する。
- [ ] PR #37をreview・mergeするか、積み重ねを維持して次へ進むか決める。
- [ ] 新規増分なら、確定した基点から `codex/` prefixの新branchを作る。
- [ ] [CONTRIBUTING](../CONTRIBUTING.md)、[執筆バックログ](../BACKLOG.md)、[タスク選択台帳](../TASK_SELECTION.md)、研究カードの正本と台帳、[出典台帳](../SOURCES.md)、[権利台帳](../RIGHTS.md)、[毎日実行する執筆タスクの仕様](DAILY_TASK.md)を読む。
- [ ] task-selection validatorを実行し、選択ID、レーン、理由を正本から再計算する。
- [ ] 同じIDの未完了Issue、branch、PR、作業メモがないか確認し、重複を作らない。
- [ ] 公式・出版社・著者・機関repositoryなどの一次資料を優先し、主張、版、査読状態、訂正・撤回・後続研究、仮定、未解決境界を一件分だけ確認する。第三者表現は複製・翻訳しない。
- [ ] 本文、演習、出典、coverage、notation、rights、実行記録を同期する。
- [ ] 句点とinline数式開始delimiterの密着0件、認証情報・個人情報0件を確認する。
- [ ] 関連example、研究カード、作業選択、権利OID、内部link、SVGを含む固定検証を行う。
- [ ] 全体検証を警告も失敗として実行し、error 0、warning 0にする。部分増分を完了しただけでAPP-001やRES-010全体を `done` にしない。
- [ ] commit、push、Draft PR作成後、GitHubから返された実URLを追跡台帳へ記録する。

## 制約と自動実行の状態

- 独断で書き換えてよいのは、この `mathematics` リポジトリの内部だけです。外部のfile、folder、設定を変更する場合は、利用者の明示的な許可を先に得ます。
- commitへ利用者の個人情報を含めません。
- リポジトリの独自部分はMIT Licenseです。外部資料の権利状態をMITへ上書きしません。
- 本文は日本語を基本とし、数式delimiterとMarkdown表示を検証します。
- 数学書用の毎日12:00（Asia/Tokyo）のCodex定期タスクは、Issue #38作成後の確認時点で存在しませんでした。利用者から「特に何もしなくてよい」と指示されたため、追加・更新・停止操作は行っていません。将来再作成するときは、リポジトリ外の設定変更として利用者の明示的な許可を得ます。

この文書はliving logではありません。状況が変わった場合は正本と新しい実行記録を更新し、この古いsnapshotを現在値として扱わないようにします。
