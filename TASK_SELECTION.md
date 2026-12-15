# 作業選択台帳

この台帳の生成範囲は `metadata/task-selection.json`、`BACKLOG.md`、`metadata/coverage.json` を正本とします。手作業で表を変更せず、正本を更新してから専用検証器を実行してください。

<!-- BEGIN GENERATED TASK SELECTION -->
基準日: 2026-12-15

## 現在の判定

| 項目 | 値 |
|---|---|
| タスク総数 | 83 |
| 候補数 | 28 |
| 研究更新対象数 | 2 |
| 通常枠カウンター | 3 / 3 |
| 研究負債 | true |
| 選択 | APP-001 |
| レーン | ordinary |
| 理由 | ordinary-after-research |
| 原因コード | ordinary-slots-due, ordinary-after-research |
| 期限到来カード | — |
| 研究対象0件の棚卸し期限 | false |

## 運用規則

- 通常タスク3枠ごとに研究負債を発生させる。
- 研究更新対象0件の監査周期と高速再確認は90日、分野再確認は365日を上限とする。
- P0は緊急レーンとして常に先行し、通常枠カウンターと研究直後ガードを消費しない。
- 研究実行の直後は、P0を挟んでも通常候補を1枠選ぶ。研究候補がなければ通常へフォールバックし、研究負債を保持する。
- 研究直後の通常枠を守った後、期限到来カードの候補となる担当RESを一般の研究順序より先にする。担当が候補でなければ期限負債を保持する。
- 各レーン内ではin-progressを先にし、その後P、R、IDの順で比較して一回に1件だけ選ぶ。

## 候補（従来比較順）

| 順位 | ID | レーン | P | R | 状態 |
|---:|---|---|---:|---:|---|
| 1 | APP-001 | ordinary | 2 | 400 | in-progress |
| 2 | RES-010 | research | 3 | 510 | in-progress |
| 3 | UNI-024 | ordinary | 2 | 400 | ready |
| 4 | UNI-026 | ordinary | 2 | 420 | ready |
| 5 | UNI-027 | ordinary | 2 | 421 | ready |
| 6 | UNI-028 | ordinary | 2 | 422 | ready |
| 7 | UNI-029 | ordinary | 2 | 423 | ready |
| 8 | UNI-030 | ordinary | 2 | 424 | ready |
| 9 | UNI-031 | ordinary | 2 | 425 | ready |
| 10 | UNI-032 | ordinary | 2 | 426 | ready |
| 11 | UNI-033 | ordinary | 2 | 427 | ready |
| 12 | UNI-034 | ordinary | 2 | 428 | ready |
| 13 | UNI-035 | ordinary | 2 | 429 | ready |
| 14 | UNI-039 | ordinary | 2 | 433 | ready |
| 15 | UNI-040 | ordinary | 2 | 434 | ready |
| 16 | UNI-041 | ordinary | 2 | 435 | ready |
| 17 | UNI-042 | ordinary | 2 | 436 | ready |
| 18 | UNI-043 | ordinary | 2 | 437 | ready |
| 19 | UNI-044 | ordinary | 2 | 438 | ready |
| 20 | UNI-045 | ordinary | 2 | 439 | ready |
| 21 | UNI-048 | ordinary | 2 | 441 | ready |
| 22 | UNI-049 | ordinary | 2 | 442 | ready |
| 23 | UNI-047 | ordinary | 2 | 443 | ready |
| 24 | RES-030 | research | 3 | 530 | ready |
| 25 | RES-040 | research | 3 | 540 | ready |
| 26 | RES-050 | research | 3 | 550 | ready |
| 27 | HIST-001 | ordinary | 3 | 570 | ready |
| 28 | QA-010 | ordinary | 3 | 580 | ready |

## 履歴

| sequence | 選択日 | ID | 実行記録 | レーン | 結果 | 完了日 |
|---:|---|---|---|---|---|---|
| 1 | 2026-08-13 | META-003 | [ops/runs/2026-08-13-META-003.md](ops/runs/2026-08-13-META-003.md) | ordinary | completed | 2026-08-14 |
| 2 | 2026-08-14 | RES-001 | [ops/runs/2026-08-14-RES-001.md](ops/runs/2026-08-14-RES-001.md) | research | completed | 2026-08-14 |
| 3 | 2026-08-14 | UNI-021 | [ops/runs/2026-08-14-UNI-021.md](ops/runs/2026-08-14-UNI-021.md) | ordinary | completed | 2026-08-14 |
| 4 | 2026-08-14 | UNI-022 | [ops/runs/2026-08-14-UNI-022.md](ops/runs/2026-08-14-UNI-022.md) | ordinary | completed | 2026-08-14 |
| 5 | 2026-08-14 | UNI-023 | [ops/runs/2026-08-14-UNI-023.md](ops/runs/2026-08-14-UNI-023.md) | ordinary | completed | 2026-08-14 |
| 6 | 2026-08-30 | RES-010 | [ops/runs/2026-08-30-RES-010.md](ops/runs/2026-08-30-RES-010.md) | research | partial | — |
| 7 | 2026-08-30 | APP-001 | [ops/runs/2026-08-30-APP-001.md](ops/runs/2026-08-30-APP-001.md) | ordinary | partial | — |
| 8 | 2026-09-05 | RES-010 | [ops/runs/2026-09-05-RES-010.md](ops/runs/2026-09-05-RES-010.md) | research | partial | — |
| 9 | 2026-09-05 | APP-001 | [ops/runs/2026-09-05-APP-001.md](ops/runs/2026-09-05-APP-001.md) | ordinary | partial | — |
| 10 | 2026-09-05 | RES-010 | [ops/runs/2026-09-05-RES-010-2.md](ops/runs/2026-09-05-RES-010-2.md) | research | partial | — |
| 11 | 2026-09-05 | APP-001 | [ops/runs/2026-09-05-APP-001-2.md](ops/runs/2026-09-05-APP-001-2.md) | ordinary | partial | — |
| 12 | 2026-09-06 | RES-010 | [ops/runs/2026-09-06-RES-010.md](ops/runs/2026-09-06-RES-010.md) | research | partial | — |
| 13 | 2026-09-06 | APP-001 | [ops/runs/2026-09-06-APP-001.md](ops/runs/2026-09-06-APP-001.md) | ordinary | partial | — |
| 14 | 2026-09-06 | RES-010 | [ops/runs/2026-09-06-RES-010-2.md](ops/runs/2026-09-06-RES-010-2.md) | research | partial | — |
| 15 | 2026-09-06 | APP-001 | [ops/runs/2026-09-06-APP-001-2.md](ops/runs/2026-09-06-APP-001-2.md) | ordinary | partial | — |
| 16 | 2026-12-05 | RES-010 | [ops/runs/2026-12-05-RES-010.md](ops/runs/2026-12-05-RES-010.md) | research | partial | — |
| 17 | 2026-12-05 | APP-001 | [ops/runs/2026-12-05-APP-001.md](ops/runs/2026-12-05-APP-001.md) | ordinary | partial | — |
| 18 | 2026-12-05 | RES-010 | [ops/runs/2026-12-05-RES-010-2.md](ops/runs/2026-12-05-RES-010-2.md) | research | partial | — |
| 19 | 2026-12-15 | APP-001 | [ops/runs/2026-12-15-APP-001.md](ops/runs/2026-12-15-APP-001.md) | ordinary | partial | — |
| 20 | 2026-12-15 | RES-010 | [ops/runs/2026-12-15-RES-010.md](ops/runs/2026-12-15-RES-010.md) | research | partial | — |
| 21 | 2026-12-15 | APP-001 | [ops/runs/2026-12-15-APP-001-2.md](ops/runs/2026-12-15-APP-001-2.md) | ordinary | partial | — |
| 22 | 2026-12-15 | RES-010 | [ops/runs/2026-12-15-RES-010-2.md](ops/runs/2026-12-15-RES-010-2.md) | research | partial | — |
| 23 | 2026-12-15 | APP-001 | [ops/runs/2026-12-15-APP-001-3.md](ops/runs/2026-12-15-APP-001-3.md) | ordinary | partial | — |
| 24 | 2026-12-15 | RES-010 | [ops/runs/2026-12-15-RES-010-3.md](ops/runs/2026-12-15-RES-010-3.md) | research | partial | — |
| 25 | 2026-12-15 | APP-001 | [ops/runs/2026-12-15-APP-001-4.md](ops/runs/2026-12-15-APP-001-4.md) | ordinary | partial | — |
| 26 | 2026-12-15 | RES-010 | [ops/runs/2026-12-15-RES-010-4.md](ops/runs/2026-12-15-RES-010-4.md) | research | partial | — |
| 27 | 2026-12-15 | APP-001 | [ops/runs/2026-12-15-APP-001-5.md](ops/runs/2026-12-15-APP-001-5.md) | ordinary | partial | — |
| 28 | 2026-12-15 | RES-010 | [ops/runs/2026-12-15-RES-010-5.md](ops/runs/2026-12-15-RES-010-5.md) | research | partial | — |
| 29 | 2026-12-15 | APP-001 | [ops/runs/2026-12-15-APP-001-6.md](ops/runs/2026-12-15-APP-001-6.md) | ordinary | partial | — |
| 30 | 2026-12-15 | RES-010 | [ops/runs/2026-12-15-RES-010-6.md](ops/runs/2026-12-15-RES-010-6.md) | research | partial | — |

組込みfixture: 31件、すべて実データと同じ選択関数で検証。
<!-- END GENERATED TASK SELECTION -->
