# 研究成果カード台帳

この台帳は、最新研究の主張を一次資料から再構成し、採否・確認経路・更新期限を人が確認できる形で示す。正本は [`metadata/research-cards.json`](metadata/research-cards.json) であり、下の生成範囲は [`scripts/validate_research_cards.ps1`](scripts/validate_research_cards.ps1) によって決定的に生成される。生成範囲を手で編集してはならない。

研究成果カードは、査読済み版とプレプリントを区別し、一次資料とは別の著者群による位置づけ資料を確認する。否定的検索は指定した検索範囲と確認日の記録であり、誤り・撤回・反例が存在しないことの証明ではない。

<!-- BEGIN GENERATED RESEARCH CARDS -->
基準日: 2026-08-14

## 集計

| 項目 | 件数 |
|---|---:|
| MSC検索プロファイル | 63 |
| 検索実行 | 1 |
| 研究カード | 1 |
| 検証済み | 1 |
| 短周期 / 分野周期 | 1 / 0 |

## 研究カード

| ID | MSC | 状態 | 公開状態 | 定理の仮定 | 主張 | 独立した位置づけ | 次回確認 | 次の担当 |
|---|---|---|---|---|---|---|---|---|
| RF-11-001 | 11B30 | 検証済み | 正式版 / 査読済み | m >= 2<br>Gはアーベル群でmG=0<br>Aは有限かつ空でない<br>\|A+A\| <= K\|A\| | Aは、位数が\|A\|以下のある部分群Hの高々(2K)^{O(m^3)}個の剰余類で被覆できる。さらにHはell A-ell Aに含まれ、ellは(2+m log K)^{O(m^3 log m)}で上から評価される。 | SRC-NAIR-2026-ADDITIVE-INFORMATION-SURVEY<br>SRC-RAGHAVAN-2026-FREIMAN-RUZSA-V2 | 2026-11-12（短周期） | RES-010 |

## 分類上の注意

| カード | 採用したMSC | メタデータ上の注意 |
|---|---|---|
| RF-11-001 | 11B30 | MathSciNetは副分類11L05、14K05も表示するが、論文内容との整合を要再確認とした。出版社ページにはMSC2020に存在しないコードと無関係なキーワードも見つかったため、いずれも採用分類として転記しない。 |

MSC小分類は現在、書式と大分類の存在だけを機械検証する。MSC2020の小分類完全一覧との照合は今後の拡張事項である。

## 検索実行

### SR-2026-08-14-RF-11-001

- カード: `RF-11-001`
- 調査期間: 2023-01-01 から 2026-08-14
- MSC: 11B30

| 検索ID | 経路 | 提供元 | 実行した式 | 結果数 | 確認数 |
|---|---|---|---|---:|---:|
| Q-ARXIV-ID | プレプリント | SRC-ARXIV-MATH | `id:2404.02244` | 1 | 1 |
| Q-PUBLISHER-DOI | 刊行状態 | SRC-GGMT-2026-MARTON-BOUNDED-TORSION | `10.5802/afst.1839` | 1 | 1 |
| Q-MATHSCINET-ID | 文献索引 | SRC-MATHSCINET | `MR5020798` | 1 | 1 |
| Q-INDEPENDENT-POSITIONING | 後続文献 | SRC-NAIR-2026-ADDITIVE-INFORMATION-SURVEY | `"Marton's conjecture" "bounded torsion" entropy survey` | 未記録 | 1 |
| Q-RAGHAVAN-FOLLOWUP | 後続文献 | SRC-RAGHAVAN-2026-FREIMAN-RUZSA-V2 | `id:2512.11217` | 1 | 1 |

| 否定的検索ID | 結果 | 関連件数 | 確認したhit（影響・解決） | 適用範囲の注意 |
|---|---|---:|---|---|
| NQ-IDENTIFIER-INTEGRITY | 関連情報あり | 2 | `NH-GGMT-ARXIV-V2-CORRECTIONS`: 主張を無効にしない / 解決済み — 現行カードは修正後のv2と正式版を使用し、修正はTheorem 1.1の結論を変更しないため、既知で解決済みの非 adverse hit とした。<br>`NH-GGMT-VOR-APPENDIX-B-X0-TYPE`: 主張を無効にしない / 解決済み — 文脈上 x_0∈G と読むべき本文不整合として記録した。正式な訂正は確認できないが、被覆論証の点の所属先に関する局所的表記で、Theorem 1.1の結論には影響しないと評価した。 | 既知の修正と本文不整合を非 adverse として記録した。正式版の主定理を無効にする訂正・撤回・反例はこの範囲で確認しなかったが、不存在の証明ではない。 |
| NQ-CLAIM-FRONTIER | 関連情報あり | 1 | `NH-RAGHAVAN-2026-GENERAL-GROUP-IMPROVEMENT`: 主張を無効にしない / 解決済み — 対象構造が凸剰余類進行で、GGMTの有界ねじれ部分群被覆を否定しない後続改善である。研究最前線の候補としてdeferし、RF-11-001の補助的な独立位置づけに用いる。 | Raghavan v2の後続改善を確認済みの非 adverse hit として記録した。調査基準日と記録した語彙・経路に限る検索であり、今後の訂正や改善を排除しない。 |

| 候補 | 採否 | 理由コード | 記録 |
|---|---|---|---|
| `10.5802/afst.1839` | 採用 | version-of-record-fixed, primary-claim-reconstructed, independent-positioning-confirmed, integrity-search-clear | 版・査読状態・主定理の範囲・独立した位置づけ・否定的検索・再確認期限をそろえ、結果カードRF-11-001へ採用した。 |
| `arXiv:2512.11217v2` | 保留 | non-peer-reviewed, later-general-group-improvement, distinct-structure-target, monitor-next-version | 一般アーベル群での後続改善として重要だが未査読であり、RF-11-001の主結果とは対象構造も異なるため、独立カードへの採用をRES-010で再検討する。 |

## MSC検索プロファイル

| MSC大分類 | 論理式のひな型 | 経路 |
|---|---|---|
| 00 | `MSC=00-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 01 | `MSC=01-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 03 | `MSC=03-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 05 | `MSC=05-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 06 | `MSC=06-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 08 | `MSC=08-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 11 | `MSC=11-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 12 | `MSC=12-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 13 | `MSC=13-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 14 | `MSC=14-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 15 | `MSC=15-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 16 | `MSC=16-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 17 | `MSC=17-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 18 | `MSC=18-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 19 | `MSC=19-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 20 | `MSC=20-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 22 | `MSC=22-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 26 | `MSC=26-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 28 | `MSC=28-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 30 | `MSC=30-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 31 | `MSC=31-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 32 | `MSC=32-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 33 | `MSC=33-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 34 | `MSC=34-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 35 | `MSC=35-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 37 | `MSC=37-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 39 | `MSC=39-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 40 | `MSC=40-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 41 | `MSC=41-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 42 | `MSC=42-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 43 | `MSC=43-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 44 | `MSC=44-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 45 | `MSC=45-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 46 | `MSC=46-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 47 | `MSC=47-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 49 | `MSC=49-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 51 | `MSC=51-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 52 | `MSC=52-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 53 | `MSC=53-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 54 | `MSC=54-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 55 | `MSC=55-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 57 | `MSC=57-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 58 | `MSC=58-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 60 | `MSC=60-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 62 | `MSC=62-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 65 | `MSC=65-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 68 | `MSC=68-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 70 | `MSC=70-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 74 | `MSC=74-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 76 | `MSC=76-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 78 | `MSC=78-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 80 | `MSC=80-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 81 | `MSC=81-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 82 | `MSC=82-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 83 | `MSC=83-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 85 | `MSC=85-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 86 | `MSC=86-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 90 | `MSC=90-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 91 | `MSC=91-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 92 | `MSC=92-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 93 | `MSC=93-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 94 | `MSC=94-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
| 97 | `MSC=97-XX AND ({objects}) AND ({properties})` | 文献索引、プレプリント |
<!-- END GENERATED RESEARCH CARDS -->
