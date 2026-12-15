# 研究成果カード台帳

この台帳は、最新研究の主張を一次資料から再構成し、採否・確認経路・更新期限を人が確認できる形で示す。正本は [`metadata/research-cards.json`](metadata/research-cards.json) であり、下の生成範囲は [`scripts/validate_research_cards.ps1`](scripts/validate_research_cards.ps1) によって決定的に生成される。生成範囲を手で編集してはならない。

研究成果カードは、査読済み版とプレプリントを区別し、一次資料とは別の著者群による位置づけ資料を確認する。否定的検索は指定した検索範囲と確認日の記録であり、誤り・撤回・反例が存在しないことの証明ではない。

<!-- BEGIN GENERATED RESEARCH CARDS -->
基準日: 2026-12-15

## 集計

| 項目 | 件数 |
|---|---:|
| MSC検索プロファイル | 63 |
| 検索実行 | 15 |
| 研究カード | 7 |
| 検証済み | 7 |
| 短周期 / 分野周期 | 7 / 0 |

## 研究カード

| ID | MSC | 状態 | 公開状態 | 定理の仮定 | 主張 | 独立した位置づけ | 次回確認 | 次の担当 |
|---|---|---|---|---|---|---|---|---|
| RF-11-001 | 11B30 | 検証済み | 正式版 / 査読済み | m >= 2<br>Gはアーベル群でmG=0<br>Aは有限かつ空でない<br>\|A+A\| <= K\|A\| | Aは、位数が\|A\|以下のある部分群Hの高々(2K)^{O(m^3)}個の剰余類で被覆できる。さらにHはell A-ell Aに含まれ、ellは(2+m log K)^{O(m^3 log m)}で上から評価される。 | SRC-NAIR-2026-ADDITIVE-INFORMATION-SURVEY<br>SRC-RAGHAVAN-2026-FREIMAN-RUZSA-V2<br>SRC-SONG-YUE-2026-MARTON-EXPONENT-V2<br>SRC-ARUNACHALAM-DUTT-GREWAL-GUPTE-2026-ALGORITHMIC-PFR-V1 | 2027-03-05（短周期） | RES-010 |
| RF-11-002 | 11M26 | 検証済み | 正式版 / 査読済み | 正の整数N、V>0、すべてのnで\|b_n\| <= 1<br>t_rは[0,T]内にあり互いの距離が1以上<br>各rで\|sum_{n=N}^{2N} b_n n^{it_r}\| >= V<br>零点密度では1/2 <= sigma <= 1<br>短区間の系では固定したepsilon>0かつx^{17/30+epsilon} <= y <= x^{0.99} | 大値点数は R <= T^{o(1)}(N^2 V^{-2}+N^{18/5}V^{-4}+T N^{12/5}V^{-4}) を満たす。1/2<=sigma<=1で、これから N(sigma,T) <= T^{15(1-sigma)/(3+5sigma)+o(1)} を得て、Inghamの評価と組み合わせると N(sigma,T) <= T^{30(1-sigma)/13+o(1)} となる。さらに所定のyについて pi(x+y)-pi(x)=y/log x+O_epsilon(y exp(-(log x)^{1/4})) を得る。 | SRC-STARICHKOVA-2025-SHORT-INTERVALS<br>SRC-CHEN-GUPTA-LI-2026-CHARACTER-LARGE-VALUES-V2 | 2027-03-15（短周期） | RES-010 |
| RF-11-003 | 11G05 | 検証済み | 正式版 / 査読済み | K/Fは数体の二次拡大<br>AはF上のアーベル多様体<br>一般の環への帰結ではRは無限、可換、Z代数として有限生成<br>Hilbert第10問題を決定問題として述べる際はRの元と多項式について固定した有効符号化を用い、入力はR係数の有限個の変数をもつ多項式で、問うのはR内の解の存在 | 任意の二次拡大K/Fに対し、rank A(F)=rank A(K)>0となるA/Fが存在する。これにより任意の数体KでZはO_K上Diophantineであり、H10(O_K)は否定的、すなわちO_K係数の多項式がO_K解をもつかを全入力で決定する算法は存在しない。Eisenträgerの移送結果を通じ、同じ否定的結論は任意の無限で有限生成な可換Z代数にも及ぶ。 | SRC-KOYMANS-PAGANO-2026-H10-ADDITIVE-COMBINATORICS<br>SRC-GARCIA-FRITZ-PASTEN-VIDAUX-2025-H10Q-EFFECTIVITY | 2027-03-15（短周期） | RES-010 |
| RF-11-004 | 11F41 | 検証済み | 正式版 / 査読済み | Fは総実体<br>piはGL_2(A_F)の尖点保型表現<br>piは非CM<br>pi_infinityは本質的平方可積分<br>nは2以上の整数 | GL_n(A_F)の尖点保型表現Pi_nが存在し、すべての場所vで rec_{F_v}(Pi_{n,v}) は Sym^{n-1} composed with rec_{F_v}(pi_v) と同型である。 | SRC-CLAY-2024-NEWTON-THORNE-AWARD | 2027-03-15（短周期） | RES-010 |
| RF-11-005 | 11F55 | 検証済み | 正式版 / 査読済み | Fは虚CM体<br>piはGL_2(A_F)の正則代数的尖点保型表現<br>piは平行重みk>=2をもつ<br>Sato--Tate結論ではpiは非CM、すなわち二次CM拡大からの代数的Hecke指標の保型誘導ではない<br>半円測度によるスカラー表示では正規化パラメータa_vが実数である | Theorem Aの正規化では、すべての有限場所vでpi_vはtemperedであり、レベルと互いに素なvのSatakeパラメータalpha_v、beta_vは \|alpha_v\|=\|beta_v\|=N(v)^{(k-1)/2} を満たす。非CMの場合、正規化した非分岐局所共役類は、ST(pi)のHaar確率測度を共役類空間へ押し出した測度に従って等分布する。a_v=(alpha_v+beta_v)/(2N(v)^{(k-1)/2})が実数なら、その分布は[-1,1]上の密度 (2/pi)sqrt(1-x^2) dx である。 | SRC-MATSUMOTO-2025-CM-RAMANUJAN-ARXIV-V3 | 2027-03-15（短周期） | RES-010 |
| RF-11-006 | 11F80 | 検証済み | 正式版 / 査読済み | FはQ_pの有限拡大<br>Oはp進体の整数環で一様化元varpiと剰余体kをもつ<br>Gは滑らかなアフィンO群スキームでG^0は簡約群、G/G^0は有限群スキーム<br>bar rho:Gamma_F -> G(k)は連続<br>成分解析では有限不分岐係数拡大後にG^0が分裂し、G/G^0が定数群スキームで、成分群への残余写像が定めるE/FについてOがmu_{p^infty}(E)を含む<br>成分定理ではG'=(G^0)'のpi_1(G')がエタール<br>成分解析の追加設定とエタール性の下で、追加の商群条件なしに一意分解性を得る次数範囲は[F:Q_p] >= 3 | R^square_bar rhoはO上平坦な局所完全交差で、相対次元はdim G_k([F:Q_p]+1)である。bar rhoは標数0へ持ち上がり、R^square_bar rhoは被約、その一般ファイバーは正規である。枠付き接空間の次元rと障害次元s=dim_k H^2(Gamma_F,ad bar rho)を用いてR=O[[x_1,...,x_r]]/(f_1,...,f_s)と表示でき、r-sは同じ期待次元に等しい。成分解析の追加設定の下でR^square_bar psi -> R^square_bar rhoは平坦であり、さらにpi_1(G')がエタールなら既約成分集合に全単射を導く。各chiについてR^{square,chi}_bar rhoとその特殊ファイバーR^{square,chi}_bar rho/varpiは局所完全交差の正規整域で、余次元[F:Q_p]まで正則である。[F:Q_p]>=3なら両方が一意分解整域となる。 | SRC-MIN-2025-EMERTON-GEE-II-ARXIV-V2 | 2027-03-15（短周期） | RES-010 |
| RF-14-001 | 14H60 | 検証済み | プレプリントのみ / 未査読 | 基礎体は標数0<br>Xは滑らかな射影曲線<br>Gは連結簡約群<br>大域・非分岐設定でmarked pointや特異接続を入れない<br>automorphic側はhalf-twisted D加群のDG圏<br>spectral側はglobal nilpotent coneにsingular supportをもつind-coherent sheafのDG圏 | Langlands関手L_G:D-mod_{1/2}(Bun_G)->IndCoh_Nilp(LS_checkG)はDG圏の同値であり、標準的なWhittaker、Hecke、Eisenstein構造と両立する。既約local system上の残るcuspidal部分では、Hecke eigensheafがvector spaceをtensorする自由度を除いて一意となるmultiplicity oneが同値を閉じる。 | SRC-QUANTA-2024-GEOMETRIC-LANGLANDS | 2027-03-05（短周期） | RES-010 |

## 分類上の注意

| カード | 採用したMSC | メタデータ上の注意 |
|---|---|---|
| RF-11-001 | 11B30 | MathSciNetは副分類11L05、14K05も表示するが、論文内容との整合を要再確認とした。出版社ページにはMSC2020に存在しないコードと無関係なキーワードも見つかったため、いずれも採用分類として転記しない。 |
| RF-11-002 | 11M26, 11N05 | Annals正式ページのPrimary 2020は11M26、Secondaryは11N05である。研究カバレッジは本台帳の主分類だけをMSC大分類11へ投影する。 |
| RF-11-003 | 11G05 | JAMS正式記録はMSC2020の11G05、03D35、03D25、11D99をすべてPrimaryとして表示する。本台帳の単一primaryMsc欄では結果の幾何的入力に対応する11G05を投影代表に選び、残る三分類はqueryBasisに保持する。出版社が優先順位を付けたという意味ではなく、研究カバレッジは代表分類のMSC大分類11だけへ投影する。 |
| RF-11-004 | 11F41, 11F80 | Annals正式ページのPrimary 2020は11F41、Secondaryは11F80である。研究カバレッジは主分類11F41だけをMSC大分類11へ投影する。 |
| RF-11-005 | 11F55, 11F80 | Cambridge正式版はMSC2020の11F55と11F80をともにPrimaryとして掲げる。内部形式ではBianchiモジュラー形式を直接表す11F55を主分類、Galois表現を表す11F80を副分類とし、研究カバレッジには主分類の大分類11だけを投影する。 |
| RF-11-006 | 11F80, 11F85 | Cambridge正式版はMSC2020の11F80と11F85をともにPrimaryとして掲げる。内部形式ではGalois表現を直接表す11F80を主分類、p進理論と局所変形を表す11F85を副分類とし、研究カバレッジには主分類の大分類11だけを投影する。 |
| RF-14-001 | 14H60, 18N25 | 五部作は代数幾何、表現論、高次圏論を横断する。曲線上のbundleとsheafのmoduliを表す14H60を主分類、高次圏を表す18N25を副分類とし、研究カバレッジは主分類の大分類14へ投影する。 |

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

### SR-2026-08-30-RF-11-002

- カード: `RF-11-002`
- 調査期間: 2024-05-01 から 2026-08-30
- MSC: 11M26, 11N05

| 検索ID | 経路 | 提供元 | 実行した式 | 結果数 | 確認数 |
|---|---|---|---|---:|---:|
| Q-GM-ARXIV-ID | プレプリント | SRC-ARXIV-MATH | `id:2405.20552v2` | 1 | 1 |
| Q-GM-PUBLISHER-DOI | 刊行状態 | SRC-GUTH-MAYNARD-2026-DIRICHLET-LARGE-VALUES | `10.4007/annals.2026.203.2.6` | 1 | 1 |
| Q-GM-MARDI-DOI | 文献索引 | SRC-MARDI-2026-GUTH-MAYNARD | `New large value estimates for Dirichlet polynomials` | 1 | 1 |
| Q-GM-INDEPENDENT-POSITIONING | 後続文献 | SRC-STARICHKOVA-2025-SHORT-INTERVALS | `Guth Maynard 30/13 17/30 primes short intervals` | 未記録 | 1 |
| Q-GM-CHARACTER-FOLLOWUP | 後続文献 | SRC-CHEN-GUPTA-LI-2026-CHARACTER-LARGE-VALUES-V2 | `id:2507.08296v2` | 1 | 1 |

| 否定的検索ID | 結果 | 関連件数 | 確認したhit（影響・解決） | 適用範囲の注意 |
|---|---|---:|---|---|
| NQ-GM-IDENTIFIER-INTEGRITY | 関連情報あり | 1 | `NH-GM-ARXIV-V2-POSITIONING-PRECISION`: 主張を無効にしない / 解決済み — 主定理の数式や系を撤回する変更ではなく、優越性を全範囲へ広げないための位置づけの精密化である。本文とカードは現行v2の限定を採用する。 | v2の位置づけ精密化を非 adverse hitとして記録した。主定理を無効にする訂正・撤回・反例は記録した範囲で確認しなかったが、不存在の証明ではない。 |
| NQ-GM-CLAIM-FRONTIER | 関連情報あり | 1 | `NH-GM-CHARACTER-EXTENSION-V2`: 主張を無効にしない / 解決済み — Riemannゼータ関数に対する元の定理を否定する資料ではなく、対象を変えた後続拡張として分離し、独立カード候補としてdeferした。 | 指標付き拡張のv2を非 adverse hitとして記録した。未査読のため元論文の正しさや一般化の確定根拠には使わない。 |

| 候補 | 採否 | 理由コード | 記録 |
|---|---|---|---|
| `10.4007/annals.2026.203.2.6` | 採用 | version-of-record-fixed, primary-claim-reconstructed, independent-positioning-confirmed, integrity-search-clear | 査読済み正式版、固定したarXiv v2本文、独立した位置づけ、後続探索、否定検索、再確認期限をそろえ、RF-11-002へ採用した。 |
| `arXiv:2507.08296v2` | 保留 | non-peer-reviewed, method-extension, distinct-l-function-family, monitor-next-version | Guth--Maynard法の指標付きL関数への後続展開として重要だが未査読であり、対象と結論も異なるため、別カード候補として再確認する。 |

### SR-2026-09-05-RF-11-003

- カード: `RF-11-003`
- 調査期間: 2024-12-01 から 2026-09-05
- MSC: 11G05, 03D35, 03D25, 11D99

| 検索ID | 経路 | 提供元 | 実行した式 | 結果数 | 確認数 |
|---|---|---|---|---:|---:|
| Q-H10-ABHS-PUBLISHER-DOI | 刊行状態 | SRC-ALPOGE-BHARGAVA-HO-SHNIDMAN-2026-RANK-STABILITY | `10.1007/s00222-025-01392-3` | 1 | 1 |
| Q-H10-CROSSREF-BIBLIOGRAPHY | 文献索引 | SRC-CROSSREF | `title and DOI exact-match search for both independent papers` | 未記録 | 2 |
| Q-H10-KP-ARXIV-V3 | プレプリント | SRC-KOYMANS-PAGANO-2025-H10-ARXIV-V3 | `id:2412.01768v3` | 1 | 1 |
| Q-H10-KP-JAMS-INDEPENDENT | 後続文献 | SRC-KOYMANS-PAGANO-2026-H10-ADDITIVE-COMBINATORICS | `Hilbert's tenth problem via additive combinatorics 10.1090/jams/1081` | 1 | 1 |
| Q-H10Q-JNT-OPEN-BOUNDARY | 後続文献 | SRC-GARCIA-FRITZ-PASTEN-VIDAUX-2025-H10Q-EFFECTIVITY | `Effectivity for existence of rational points is undecidable 10.1016/j.jnt.2025.01.023 H10(Q) open` | 1 | 1 |

| 否定的検索ID | 結果 | 関連件数 | 確認したhit（影響・解決） | 適用範囲の注意 |
|---|---|---:|---|---|
| NQ-H10-ABHS-INTEGRITY | 関連する問題なし | 0 | なし | 主定理を無効にする訂正・撤回・反例は記録した範囲で確認しなかったが、不存在を証明するものではない。 |
| NQ-H10-KP-INTEGRITY | 関連する問題なし | 0 | なし | 独立証明を無効にする訂正・撤回・反例は記録した範囲で確認しなかったが、将来の問題や更新を排除しない。 |

| 候補 | 採否 | 理由コード | 記録 |
|---|---|---|---|
| `10.1007/s00222-025-01392-3` | 採用 | version-of-record-fixed, primary-claim-reconstructed, independent-peer-reviewed-proof, integrity-search-clear | 全文公開の査読済み正式版から主定理・系・証明地図を再構成し、別著者群によるJAMSの独立証明、否定検索、再確認期限をそろえてRF-11-003へ採用した。 |
| `10.1090/jams/1081` | 保留 | independent-peer-reviewed-proof, same-main-consequence, distinct-rank-stability-method, monitor-corrections | 同じ主要帰結を別手法で得る独立した査読済み論文として確認経路に採用した。別カードとして重複計上せず、方法比較と今後の更新をRES-010で追跡する。 |

### SR-2026-09-05-RF-11-004

- カード: `RF-11-004`
- 調査期間: 2022-12-07 から 2026-09-05
- MSC: 11F41, 11F80

| 検索ID | 経路 | 提供元 | 実行した式 | 結果数 | 確認数 |
|---|---|---|---|---:|---:|
| Q-NT-SYMMETRIC-POWER-ANNALS-DOI | 刊行状態 | SRC-NEWTON-THORNE-2026-HILBERT-SYMMETRIC-POWER-VOR | `10.4007/annals.2026.203.1.4` | 1 | 1 |
| Q-NT-SYMMETRIC-POWER-CAMBRIDGE-AAM | 後続文献 | SRC-NEWTON-THORNE-2026-HILBERT-SYMMETRIC-POWER-AAM | `10.17863/CAM.125768 accepted manuscript symmetric power functoriality` | 1 | 1 |
| Q-NT-SYMMETRIC-POWER-ARXIV-V2 | プレプリント | SRC-NEWTON-THORNE-2025-HILBERT-SYMMETRIC-POWER-ARXIV-V2 | `id:2212.03595v2` | 1 | 1 |
| Q-NT-SYMMETRIC-POWER-CLAY-POSITIONING | 文献索引 | SRC-CLAY-2024-NEWTON-THORNE-AWARD | `site:claymath.org Newton Thorne 2024 Clay Research Award symmetric power functoriality` | 1 | 1 |

| 否定的検索ID | 結果 | 関連件数 | 確認したhit（影響・解決） | 適用範囲の注意 |
|---|---|---:|---|---|
| NQ-NT-SYMMETRIC-POWER-PUBLICATION-INTEGRITY | 関連する問題なし | 0 | なし | 確認した公式記録では主定理を無効にする訂正・撤回・反例を見つけなかった。Crossmarkでは当該contentの更新データを取得できず、不存在を証明するものではない。 |
| NQ-NT-SYMMETRIC-POWER-PREPRINT-INTEGRITY | 関連する問題なし | 0 | なし | v2がaccepted versionで初版から定理番号を変更したことは確認したが、主結果を無効にする訂正・撤回・反例は記録範囲で見つからなかった。不在を証明するものではない。 |

| 候補 | 採否 | 理由コード | 記録 |
|---|---|---|---|
| `10.4007/annals.2026.203.1.4` | 採用 | version-of-record-fixed, primary-claim-reconstructed, independent-positioning-confirmed, integrity-search-clear | 査読済み正式版、CC BY 4.0の受理稿、accepted versionと表示された固定arXiv v2、独立した重要性の位置づけ、否定検索、再確認期限をそろえ、RF-11-004へ採用した。 |
| `10.1017/fmp.2024.29` | 保留 | adjacent-result, later-stronger-result, frontier-comparison-incomplete, separate-card-required | Bianchiモジュラー形式のRamanujan・Sato--Tateは相補的な重要成果だが、potential automorphyとactual functoriality、平行重み境界、その後のより広い未査読結果を比較する必要があるため、独立カード候補としてRES-010へ残す。 |

### SR-2026-09-06-RF-11-005

- カード: `RF-11-005`
- 調査期間: 2023-09-27 から 2026-09-06
- MSC: 11F55, 11F80

| 検索ID | 経路 | 提供元 | 実行した式 | 結果数 | 確認数 |
|---|---|---|---|---:|---:|
| Q-BCGNT-BIANCHI-CAMBRIDGE-VOR | 刊行状態 | SRC-BOXER-CALEGARI-GEE-NEWTON-THORNE-2025-BIANCHI-VOR | `10.1017/fmp.2024.29` | 1 | 1 |
| Q-BCGNT-BIANCHI-ARXIV-V3 | プレプリント | SRC-BOXER-CALEGARI-GEE-NEWTON-THORNE-2025-BIANCHI-ARXIV-V3 | `id:2309.15880v3` | 1 | 1 |
| Q-BCGNT-BIANCHI-CAMBRIDGE-REPOSITORY | 文献索引 | SRC-BOXER-CALEGARI-GEE-NEWTON-THORNE-2025-BIANCHI-REPOSITORY | `10.17863/CAM.125769 Bianchi Ramanujan Sato-Tate` | 1 | 1 |
| Q-BCGNT-BIANCHI-MATSUMOTO-FOLLOWUP | 後続文献 | SRC-MATSUMOTO-2025-CM-RAMANUJAN-ARXIV-V3 | `id:2312.01551v3 Ramanujan CM field parallel weight Bianchi` | 1 | 1 |

| 否定的検索ID | 結果 | 関連件数 | 確認したhit（影響・解決） | 適用範囲の注意 |
|---|---|---:|---|---|
| NQ-BCGNT-BIANCHI-PUBLICATION-INTEGRITY | 関連情報あり | 2 | `NH-BCGNT-ARXIV-V3-SECTION-2-1-CORRECTION`: 主張を無効にしない / 解決済み — 技術的説明にはv3の修正後の定義を用いる。修正は尺度因子を単元のp乗として取り扱う局所事項で、Theorems A・Bの対象、仮定、結論を変えないことを定理文と導出で照合した。<br>`NH-BCGNT-THEOREM-7-2-3-SPI-INCONSISTENCY`: 主張を無効にしない / 解決済み — IntroductionのTheorem B、直前の共役類の定義、Euler積を合わせ、有限個のramifiedな場所をS_piとして除く意味に限定して読む。公式erratumは確認していないため推定訂正として明記し、主張本文にはTheorem Bの『レベルと互いに素な有限場所』という安全な表現を使う。 | 第2.1節の訂正とTheorem 7.2.3の集合名不整合を非adverseとして解決した。主結果を無効にする撤回・反例は記録範囲で確認しなかったが、不在を証明するものではない。 |
| NQ-BCGNT-BIANCHI-FRONTIER-INTEGRITY | 関連情報あり | 1 | `NH-MATSUMOTO-2025-NONPARALLEL-RAMANUJAN`: 主張を無効にしない / 解決済み — 査読済み2025年論文の反例ではなく、別著者・別手法による後続一般化として分離する。虚二次体では平行重み性が自動なのでBianchiに対する元の結論を弱めない。Sato--Tateの平行重みなしの正確な全量化は別カード候補としてdeferし、版更新と査読状態を監視する。 | Matsumoto v3は未査読であり、RF-11-005の査読済み根拠やSato--Tate全体の独立査読確認には数えない。今後の正式刊行・改訂で位置づけが変わり得る。 |

| 候補 | 採否 | 理由コード | 記録 |
|---|---|---|---|
| `10.1017/fmp.2024.29` | 採用 | version-of-record-fixed, primary-claim-reconstructed, independent-followup-confirmed, non-adverse-source-inconsistencies-resolved, frontier-boundary-recorded | 査読済み正式版、固定arXiv v3、機関リポジトリ、別著者による後続確認、既知の非adverseな訂正と本文不整合、再確認期限をそろえ、RF-11-005へ独立採用した。 |
| `arXiv:2312.01551v3` | 保留 | non-peer-reviewed, later-stronger-result, parallel-weight-removed-for-ramanujan, sato-tate-formulation-requires-separate-audit, monitor-next-version | 平行重みを外したRamanujanとより広い局所大域両立性を与える重要な後続結果だが未査読であり、Sato--Tate側の正確な射程も別途比較が必要なため、独立カード候補として再確認する。 |

### SR-2026-09-06-RF-11-006

- カード: `RF-11-006`
- 調査期間: 2024-04-22 から 2026-09-06
- MSC: 11F80, 11F85

| 検索ID | 経路 | 提供元 | 実行した式 | 結果数 | 確認数 |
|---|---|---|---|---:|---:|
| Q-PQ-REDUCTIVE-CAMBRIDGE-VOR | 刊行状態 | SRC-PASKUNAS-QUAST-2026-REDUCTIVE-GALOIS-VOR | `10.1017/fmp.2026.10030` | 1 | 1 |
| Q-PQ-REDUCTIVE-ARXIV-V2 | プレプリント | SRC-PASKUNAS-QUAST-2026-REDUCTIVE-GALOIS-ARXIV-V2 | `id:2404.14622v2` | 1 | 1 |
| Q-PQ-MIN-INDEPENDENT-DOWNSTREAM | 後続文献 | SRC-MIN-2025-EMERTON-GEE-II-ARXIV-V2 | `id:2411.12661v2 Theorem 1.11 Paškūnas Quast local complete intersection` | 1 | 1 |
| Q-PQ-REDUCTIVE-ZBMATH-RECORD | 文献索引 | SRC-ZBMATH-PASKUNAS-QUAST-2026-8196418 | `Zbl 8196418` | 1 | 1 |

| 否定的検索ID | 結果 | 関連件数 | 確認したhit（影響・解決） | 適用範囲の注意 |
|---|---|---:|---|---|
| NQ-PQ-REDUCTIVE-PUBLICATION-INTEGRITY | 関連情報あり | 1 | `NH-PQ-DISTINCT-2024-CORRIGENDUM`: 主張を無効にしない / 解決済み — 元論文DOI 10.1017/fmp.2023.25とcorrigendum DOI 10.1017/fmp.2024.3を照合し、2026年の一般化簡約群論文DOI 10.1017/fmp.2026.10030には適用しない。主カードの訂正資料にも数えない。 | 別論文の所属名訂正を非adverseな識別hitとして解決した。2026年の主結果を無効にする訂正・撤回・反例は記録範囲で確認しなかったが、不在を証明するものではない。 |
| NQ-PQ-REDUCTIVE-SOURCE-VERSION-DIFFERENCE | 関連情報あり | 1 | `NH-PQ-ARXIV-V2-DIMENSION-OMISSION`: 主張を無効にしない / 解決済み — Cambridge正式版のTheorem 16.2はdim Hhat_k([F:Q_p]+1)と記し、Theorem 1.1、Corollary 13.27、Theorem 16.2の証明もこの因子を支持する。正式版の式を採用し、刊行時に解消された局所的な誤記として扱う。 | 主定理1.1や論文の主要結論を変えない非adverseな局所的版差として解決した。式の照合には正式版を優先し、他の版差が存在しないことまでは保証しない。 |

| 候補 | 採否 | 理由コード | 記録 |
|---|---|---|---|
| `10.1017/fmp.2026.10030` | 採用 | version-of-record-fixed, primary-claim-reconstructed, independent-downstream-use-confirmed, component-hypotheses-separated, non-adverse-title-collision-resolved, non-adverse-source-version-difference-resolved | 査読済み正式版、査読報告後の固定arXiv第2版、別著者による明示的な下流利用、追加仮定を要する成分定理、題名衝突と局所的版差を分けた否定検索、再確認期限をそろえ、RF-11-006へ採用した。 |
| `arXiv:2411.12661v2` | 保留 | independent-downstream-use, non-peer-reviewed, not-an-independent-proof, monitor-publication-status | 一次論文の局所完全交差定理をEmerton--Geeスタックの古典性へ実際に用いる独立著者の後続研究である。主結果の代替候補ではなく、未査読なので正式刊行と新版を再確認する。 |

### SR-2026-12-05-RF-11-001-RECHECK

- カード: `RF-11-001`
- 調査期間: 2026-08-15 から 2026-12-05
- MSC: 11B30

| 検索ID | 経路 | 提供元 | 実行した式 | 結果数 | 確認数 |
|---|---|---|---|---:|---:|
| Q-MARTON-RECHECK-PUBLISHER-DOI | 刊行状態 | SRC-GGMT-2026-MARTON-BOUNDED-TORSION | `10.5802/afst.1839 correction erratum retraction` | 1 | 1 |
| Q-MARTON-RECHECK-ARXIV-V2 | プレプリント | SRC-GGMT-2024-MARTON-ARXIV-V2 | `id:2404.02244v2` | 1 | 1 |
| Q-MARTON-SONG-YUE-V2 | プレプリント | SRC-SONG-YUE-2026-MARTON-EXPONENT-V2 | `id:2608.30336v2 Marton 5.287` | 1 | 1 |
| Q-MARTON-ALGORITHMIC-V1 | 後続文献 | SRC-ARUNACHALAM-DUTT-GREWAL-GUPTE-2026-ALGORITHMIC-PFR-V1 | `id:2609.20771v1 Marton's conjecture polynomial time` | 1 | 1 |
| Q-MARTON-LEAN-FORMALIZATION | 文献索引 | SRC-TEORTH-PFR-LEAN-FORMALIZATION-2026 | `teorth pfr formalization.yaml torsion_pfr_conjecture sorry_count 0` | 1 | 1 |

| 否定的検索ID | 結果 | 関連件数 | 確認したhit（影響・解決） | 適用範囲の注意 |
|---|---|---:|---|---|
| NQ-MARTON-RECHECK-INTEGRITY | 関連する問題なし | 0 | なし | 前回記録済みのv2修正と正式版Appendix Bの局所的不整合を除き、主定理を無効にする新しい訂正・撤回・反例は確認しなかった。不在を証明するものではない。 |
| NQ-MARTON-RECHECK-FRONTIER | 関連情報あり | 3 | `NH-MARTON-SONG-YUE-EXPONENT-5287`: 主張を無効にしない / 解決済み — 一般の有界指数群への反例や同じ指数の証明ではなく、特殊場合の後続改善として版をv2に固定して分離した。<br>`NH-MARTON-ALGORITHMIC-PFR-V1`: 主張を無効にしない / 解決済み — 原論文の非算法的な存在定理を否定せず、特殊場合と入力模型を限定した算法的後続結果として記録した。<br>`NH-MARTON-LEAN-FORMALIZATION-COMPLETE`: 主張を無効にしない / 解決済み — 機械検査済み確認として採用するが、原論文に由来する数学であり、独立証明や査読の代替、原論文の全系の形式化とは扱わない。 | 二つの新論文は未査読であり、形式化は原論文由来である。いずれも査読済み一般定理の置換や独立査読確認には数えない。 |

| 候補 | 採否 | 理由コード | 記録 |
|---|---|---|---|
| `10.5802/afst.1839` | 保留 | already-adopted, integrity-recheck-clear, frontier-updated, scope-preserved | 既存の採用判断を維持する再確認であり、新たな採用候補として重複計上せず、特殊場合の指数改善、算法版、形式化を分離して更新した。 |
| `arXiv:2608.30336v2` | 保留 | non-peer-reviewed, characteristic-two-special-case, improved-covering-exponent, monitor-next-version | F_2^nの重要な定量改善だが未査読で一般mの定理とは射程が異なるため、独立カード候補として継続監視する。 |
| `arXiv:2609.20771v1` | 保留 | non-peer-reviewed, algorithmic-special-case, oracle-model-required, monitor-next-version | 算法的進展として重要だが未査読で、F_2^nとoracle入力模型に限るため、一般のbounded-torsion定理を置き換えない。 |

### SR-2026-12-05-RF-14-001

- カード: `RF-14-001`
- 調査期間: 2024-05-06 から 2026-12-05
- MSC: 14H60, 18N25

| 検索ID | 経路 | 提供元 | 実行した式 | 結果数 | 確認数 |
|---|---|---|---|---:|---:|
| Q-GLC-FIVE-ARXIV | プレプリント | SRC-GAITSGORY-RASKIN-GLC-V-ARXIV-V3 | `id_list=2405.03599,2405.03648,2409.07051,2409.08670,2409.09856` | 5 | 5 |
| Q-GLC-OFFICIAL-PROJECT | 刊行状態 | SRC-MPIM-GAITSGORY-GLC-PROJECT | `people.mpim-bonn.mpg.de/gaitsgde/GLC` | 1 | 1 |
| Q-GLC-INDEPENDENT-POSITIONING | 後続文献 | SRC-QUANTA-2024-GEOMETRIC-LANGLANDS | `Quanta geometric Langlands proof Scholze Ben-Zvi Beilinson` | 1 | 1 |
| Q-GLC-IAS-INSTITUTIONAL-RECORD | 文献索引 | SRC-IAS-2025-GAITSGORY-BREAKTHROUGH | `IAS Gaitsgory 2025 Breakthrough Prize geometric Langlands` | 1 | 1 |

| 否定的検索ID | 結果 | 関連件数 | 確認したhit（影響・解決） | 適用範囲の注意 |
|---|---|---:|---|---|
| NQ-GLC-FIVE-PUBLICATION-INTEGRITY | 関連する問題なし | 0 | なし | 五部作全体の査読済み正式版と主定理を無効にする訂正・撤回・反例は記録範囲で確認しなかったが、不在を証明するものではない。 |
| NQ-GLC-FIVE-FRONTIER-BOUNDARY | 関連する問題なし | 0 | なし | 射程外の分野に別の部分結果がないという意味ではない。五部作が直接証明する範囲の境界だけを記録した。 |

| 候補 | 採否 | 理由コード | 記録 |
|---|---|---|---|
| `arXiv:2405.03599v3,2405.03648v3,2409.07051v1,2409.08670v1,2409.09856v3` | 採用 | primary-series-fixed, claim-scope-reconstructed, independent-positioning-confirmed, preprint-status-explicit, unramified-boundary-recorded | 五本の固定版、著者公式集約、独立した位置づけ、資料状態、古典的・ramified・正標数への境界、再確認期限をそろえ、RF-14-001へ採用した。 |

### SR-2026-12-15-RF-11-001-SUPPLEMENT

- カード: `RF-11-001`
- 調査期間: 2026-04-01 から 2026-12-15
- MSC: 11B30

| 検索ID | 経路 | 提供元 | 実行した式 | 結果数 | 確認数 |
|---|---|---|---|---:|---:|
| Q-PFR-SUP-INDEX | 文献索引 | SRC-CASTRO-SILVA-2026-ALGORITHMIC-PFR-V1 | `arXiv:2604.04547v1` | 1 | 1 |
| Q-PFR-SUP-APRIL | プレプリント | SRC-CASTRO-SILVA-2026-ALGORITHMIC-PFR-V1 | `2604.04547v1 Theorem 1.2` | 1 | 1 |
| Q-PFR-SUP-ECCC | 後続文献 | SRC-ARUNACHALAM-DUTT-GREWAL-GUPTE-2026-ALGORITHMIC-PFR-V1 | `ECCC TR26-189 Theorem 1.2` | 1 | 1 |
| Q-PFR-SUP-STATUS | 刊行状態 | SRC-ARUNACHALAM-DUTT-GREWAL-GUPTE-2026-ALGORITHMIC-PFR-V1 | `arXiv:2609.20771v1` | 1 | 1 |

| 否定的検索ID | 結果 | 関連件数 | 確認したhit（影響・解決） | 適用範囲の注意 |
|---|---|---:|---|---|
| NQ-PFR-SUP-1 | 関連する問題なし | 0 | なし | 問題の不在を保証しない。全証明の再検証は未実施。 |
| NQ-PFR-SUP-2 | 関連する問題なし | 0 | なし | 確認した範囲では訂正・撤回を見つけなかった。査読済みとの判断には使わない。 |

| 候補 | 採否 | 理由コード | 記録 |
|---|---|---|---|
| `arXiv:2604.04547v1` | 保留 | different-conclusion, monitor-next-version | 倍加定数を固定した算法版。定理1.2とその直後を合わせて読んだ。 |
| `arXiv:2609.20771v1` | 保留 | different-conclusion, monitor-next-version | 倍加定数も変数に含む算法版。入力と出力を明示し、一般の有界指数群には拡張しない。 |

### SR-2026-12-15-RF-11-002-RECHECK

- カード: `RF-11-002`
- 調査期間: 2026-08-31 から 2026-12-15
- MSC: 11M26, 11N05

| 検索ID | 経路 | 提供元 | 実行した式 | 結果数 | 確認数 |
|---|---|---|---|---:|---:|
| Q-GM-RECHECK-ANNALS | 刊行状態 | SRC-GUTH-MAYNARD-2026-DIRICHLET-LARGE-VALUES | `10.4007/annals.2026.203.2.6` | 1 | 1 |
| Q-GM-RECHECK-ARXIV | プレプリント | SRC-GUTH-MAYNARD-2026-ARXIV-V2 | `arXiv:2405.20552v2` | 1 | 1 |
| Q-GM-RECHECK-MARDI | 文献索引 | SRC-MARDI-2026-GUTH-MAYNARD | `New large value estimates for Dirichlet polynomials` | 1 | 1 |
| Q-GM-RECHECK-CHARACTERS | 後続文献 | SRC-CHEN-GUPTA-LI-2026-CHARACTER-LARGE-VALUES-V2 | `arXiv:2507.08296v2` | 1 | 1 |
| Q-GM-RECHECK-TRILINEAR | 後続文献 | SRC-LI-2026-TRILINEAR-V2 | `arXiv:2610.18923v2` | 1 | 1 |

| 否定的検索ID | 結果 | 関連件数 | 確認したhit（影響・解決） | 適用範囲の注意 |
|---|---|---:|---|---|
| NQ-GM-RECHECK-INTEGRITY | 関連する問題なし | 0 | なし | 主結果を覆す新しい訂正・撤回・反例は確認しなかった。調べた範囲を超えて不在を保証しない。 |
| NQ-GM-RECHECK-FRONTIER | 関連情報あり | 2 | `NH-GM-RECHECK-CHARACTERS`: 主張を無効にしない / 解決済み — 指標付きの族を扱うため、ゼータ関数に対する指数と区別した。<br>`NH-GM-RECHECK-TRILINEAR`: 主張を無効にしない / 解決済み — 定理1の条件の改善と、素数計数の漸近式の適用範囲を区別した。 | 後続2件は版を固定した候補であり、査読済みの主定理の置換や独立証明には用いない。 |

| 候補 | 採否 | 理由コード | 記録 |
|---|---|---|---|
| `10.4007/annals.2026.203.2.6` | 保留 | already-adopted, integrity-recheck-clear, scope-preserved | 採用済みの結論を維持し、同じ論文を重複して採用しない。 |
| `arXiv:2507.08296v2` | 保留 | different-family, monitor-next-version | 指標付きの族に対する結果として刊行状況を継続確認する。 |
| `arXiv:2610.18923v2` | 保留 | different-conclusion, monitor-next-version | 三重和の評価に関する後続候補として版、依存結果と査読状況を追う。 |

### SR-2026-12-15-RF-11-003-RECHECK

- カード: `RF-11-003`
- 調査期間: 2026-09-06 から 2026-12-15
- MSC: 11G05, 03D35, 03D25, 11D99

| 検索ID | 経路 | 提供元 | 実行した式 | 結果数 | 確認数 |
|---|---|---|---|---:|---:|
| Q-H10-RECHECK-ABHS | 刊行状態 | SRC-ALPOGE-BHARGAVA-HO-SHNIDMAN-2026-RANK-STABILITY | `10.1007/s00222-025-01392-3` | 1 | 1 |
| Q-H10-RECHECK-JAMS | 文献索引 | SRC-CROSSREF | `10.1090/jams/1081` | 1 | 1 |
| Q-H10-RECHECK-KP | プレプリント | SRC-KOYMANS-PAGANO-2025-H10-ARXIV-V3 | `arXiv:2412.01768v3` | 1 | 1 |
| Q-H10-RECHECK-Q | 後続文献 | SRC-BHARGAVA-BURUNGALE-2026-H10Q-V2 | `arXiv:2611.16130v2` | 1 | 1 |
| Q-H10-RECHECK-K | 後続文献 | SRC-BHARGAVA-BURUNGALE-2026-H10K-V2 | `arXiv:2612.08971v2` | 1 | 1 |

| 否定的検索ID | 結果 | 関連件数 | 確認したhit（影響・解決） | 適用範囲の注意 |
|---|---|---:|---|---|
| NQ-H10-RECHECK-ABHS | 関連する問題なし | 0 | なし | 検索範囲で主結論を覆す情報を確認しなかった。不在の証明には使えない。 |
| NQ-H10-RECHECK-KP | 関連する問題なし | 0 | なし | 全補題の再証明や全データベースの網羅は行っていない。 |
| NQ-H10-RECHECK-FRONTIER | 関連情報あり | 2 | `NH-H10-RECHECK-Q`: 主張を無効にしない / 解決済み — 整数環の定理からの帰結とせず、有理数体についての続報として区別した。<br>`NH-H10-RECHECK-K`: 主張を無効にしない / 解決済み — 一般の場合が依存する数体上の abc 予想の証明も検証対象に残した。 | 2件はプレプリントであり、整数環の主定理の採否は変更しない。 |

| 候補 | 採否 | 理由コード | 記録 |
|---|---|---|---|
| `10.1007/s00222-025-01392-3` | 保留 | already-adopted, scope-preserved | 既採用の整数環の系の範囲を維持する。 |
| `arXiv:2611.16130v2` | 保留 | different-conclusion, monitor-next-version | 有理数体の候補として次数の評価と査読を追う。 |
| `arXiv:2612.08971v2` | 保留 | different-conclusion, monitor-next-version | 数体全般への拡張の依存先と査読を追う。 |

### SR-2026-12-15-RF-11-004-RECHECK

- カード: `RF-11-004`
- 調査期間: 2026-09-06 から 2026-12-15
- MSC: 11F41, 11F80

| 検索ID | 経路 | 提供元 | 実行した式 | 結果数 | 確認数 |
|---|---|---|---|---:|---:|
| Q-NT-RECHECK-ANNALS | 刊行状態 | SRC-NEWTON-THORNE-2026-HILBERT-SYMMETRIC-POWER-VOR | `10.4007/annals.2026.203.1.4` | 1 | 1 |
| Q-NT-RECHECK-CAMBRIDGE | 文献索引 | SRC-NEWTON-THORNE-2026-HILBERT-SYMMETRIC-POWER-AAM | `10.17863/CAM.125768` | 1 | 1 |
| Q-NT-RECHECK-ARXIV | プレプリント | SRC-NEWTON-THORNE-2025-HILBERT-SYMMETRIC-POWER-ARXIV-V2 | `arXiv:2212.03595v2` | 1 | 1 |
| Q-NT-RECHECK-CLAY | 後続文献 | SRC-CLAY-2024-NEWTON-THORNE-AWARD | `2024 Clay Research Award (Newton and Thorne)` | 1 | 1 |
| Q-NT-RECHECK-BASE-CHANGE | 後続文献 | SRC-CLOZEL-NEWTON-THORNE-2024-BASE-CHANGE-V2 | `arXiv:2312.01774v2` | 1 | 1 |

| 否定的検索ID | 結果 | 関連件数 | 確認したhit（影響・解決） | 適用範囲の注意 |
|---|---|---:|---|---|
| NQ-NT-RECHECK-ANNALS | 関連する問題なし | 0 | なし | 検索範囲で主結論を覆す訂正・撤回は未確認。Crossrefの更新関係は今回取得できなかった。 |
| NQ-NT-RECHECK-PREPRINT | 関連する問題なし | 0 | なし | 全証明の再検証ではなく、検索範囲外の訂正・反例を排除しない。 |

| 候補 | 採否 | 理由コード | 記録 |
|---|---|---|---|
| `10.4007/annals.2026.203.1.4` | 保留 | already-adopted, scope-preserved | 総実体上の定理Aの採用を維持し、同論文のCM体上の定理6.5第2項と分けて説明した。 |
| `arXiv:2312.01774v2` | 保留 | different-conclusion, monitor-next-version | 有理数体からの基底変換を比較資料とし、版更新と刊行状況を追う。 |

### SR-2026-12-15-RF-11-005-RECHECK

- カード: `RF-11-005`
- 調査期間: 2026-09-07 から 2026-12-15
- MSC: 11F55, 11F80

| 検索ID | 経路 | 提供元 | 実行した式 | 結果数 | 確認数 |
|---|---|---|---|---:|---:|
| Q-BCGNT-RECHECK-VOR | 刊行状態 | SRC-BOXER-CALEGARI-GEE-NEWTON-THORNE-2025-BIANCHI-VOR | `10.1017/fmp.2024.29` | 1 | 1 |
| Q-BCGNT-RECHECK-CAMBRIDGE | 文献索引 | SRC-BOXER-CALEGARI-GEE-NEWTON-THORNE-2025-BIANCHI-REPOSITORY | `10.17863/CAM.125769` | 1 | 1 |
| Q-BCGNT-RECHECK-ARXIV | プレプリント | SRC-BOXER-CALEGARI-GEE-NEWTON-THORNE-2025-BIANCHI-ARXIV-V3 | `arXiv:2309.15880v3` | 1 | 1 |
| Q-BCGNT-RECHECK-MATSUMOTO | 後続文献 | SRC-MATSUMOTO-2025-CM-RAMANUJAN-ARXIV-V3 | `arXiv:2312.01551v3` | 1 | 1 |
| Q-BCGNT-RECHECK-DUKE | 刊行状態 | SRC-MATSUMOTO-2026-CM-RAMANUJAN-DUKE | `10.1215/00127094-2025-0079` | 1 | 1 |

| 否定的検索ID | 結果 | 関連件数 | 確認したhit（影響・解決） | 適用範囲の注意 |
|---|---|---:|---|---|
| NQ-BCGNT-RECHECK-VOR | 関連情報あり | 1 | `NH-BCGNT-RECHECK-SPI`: 主張を無効にしない / 解決済み — 導入の定理Bと直前の定義に合わせ、非分岐場所を走らせると明示した。 | 既知の表記の問題。新たな公式訂正を確認したという意味ではない。 |
| NQ-BCGNT-RECHECK-ARXIV | 関連情報あり | 1 | `NH-BCGNT-RECHECK-SCALE`: 主張を無効にしない / 解決済み — 前回記録の局所修正と照合し、定理A・Bの採用判断を維持した。 | 全補題の再証明は行っていない。 |
| NQ-BCGNT-RECHECK-DUKE | 関連情報あり | 1 | `NH-BCGNT-RECHECK-PUBLICATION`: 主張を無効にしない / 解決済み — 未査読との断定を改め、定理番号は照合した著者稿第3版に限定した。 | 掲載記録の確認であり、刊行版と著者稿の同一性の証明には使わない。 |

| 候補 | 採否 | 理由コード | 記録 |
|---|---|---|---|
| `10.1017/fmp.2024.29` | 保留 | already-adopted, scope-preserved | 平行重みの主定理を維持し、定理7.2.1の強既約性による分岐を明示した。 |
| `10.1215/00127094-2025-0079` | 保留 | different-conclusion, monitor-next-version | 掲載記録は更新した。松本の著者稿と刊行版の対応、行列式の条件、分布への推論は別に検証する。 |

### SR-2026-12-15-RF-11-005-SUPPLEMENT

- カード: `RF-11-005`
- 調査期間: 2026-07-01 から 2026-12-15
- MSC: 11F55, 11F80, 11F75, 11F70, 11F33

| 検索ID | 経路 | 提供元 | 実行した式 | 結果数 | 確認数 |
|---|---|---|---|---:|---:|
| Q-CM-SUP-INDEX | 文献索引 | SRC-ACHTW-2026-CM-AT-P-V1 | `arXiv:2607.11763v1` | 1 | 1 |
| Q-CM-SUP-JULY | プレプリント | SRC-ACHTW-2026-CM-AT-P-V1 | `2607.11763 1.2.1. Theorem` | 1 | 1 |
| Q-CM-SUP-DEC | 後続文献 | SRC-HEVESI-MCDONALD-2026-CM-V1 | `2612.01671 Theorem 1.1 and Theorem 3.6` | 1 | 1 |
| Q-CM-SUP-STATUS | 刊行状態 | SRC-HEVESI-MCDONALD-2026-CM-V1 | `arXiv:2612.01671v1` | 1 | 1 |

| 否定的検索ID | 結果 | 関連件数 | 確認したhit（影響・解決） | 適用範囲の注意 |
|---|---|---:|---|---|
| NQ-CM-SUP-1 | 関連する問題なし | 0 | なし | 問題の不在を保証しない。全証明の再検証は未実施。 |
| NQ-CM-SUP-2 | 関連する問題なし | 0 | なし | 確認した範囲では訂正・撤回を見つけなかった。査読済みとの判断には使わない。 |

| 候補 | 採否 | 理由コード | 記録 |
|---|---|---|---|
| `arXiv:2607.11763v1` | 保留 | different-conclusion, monitor-next-version | 7月稿の定理1.2.1は係数の素数の上での主張。等分布の強化ではない。 |
| `arXiv:2612.01671v1` | 保留 | different-conclusion, monitor-next-version | 12月稿は先行稿の結論の一部を別証明したと報告する。共著者と入力を共有する。 |

### SR-2026-12-15-RF-11-006-RECHECK

- カード: `RF-11-006`
- 調査期間: 2026-09-07 から 2026-12-15
- MSC: 11F80, 11F85

| 検索ID | 経路 | 提供元 | 実行した式 | 結果数 | 確認数 |
|---|---|---|---|---:|---:|
| Q-PQ-RECHECK-VOR | 刊行状態 | SRC-PASKUNAS-QUAST-2026-REDUCTIVE-GALOIS-VOR | `10.1017/fmp.2026.10030` | 1 | 1 |
| Q-PQ-RECHECK-ZBMATH | 文献索引 | SRC-ZBMATH-PASKUNAS-QUAST-2026-8196418 | `Zbl 8196418` | 未記録 | 0 |
| Q-PQ-RECHECK-ARXIV | プレプリント | SRC-PASKUNAS-QUAST-2026-REDUCTIVE-GALOIS-ARXIV-V2 | `arXiv:2404.14622v2` | 1 | 1 |
| Q-PQ-RECHECK-MIN | 後続文献 | SRC-MIN-2025-EMERTON-GEE-II-ARXIV-V2 | `arXiv:2411.12661v2` | 1 | 1 |
| Q-PQ-RECHECK-PUBLICATIONS | 刊行状態 | SRC-MIN-2026-AUTHOR-PUBLICATIONS | `Classicality of derived Emerton–Gee stack II: generalised reductive groups` | 1 | 1 |

| 否定的検索ID | 結果 | 関連件数 | 確認したhit（影響・解決） | 適用範囲の注意 |
|---|---|---:|---|---|
| NQ-PQ-RECHECK-VOR | 関連情報あり | 1 | `NH-PQ-RECHECK-VOR`: 主張を無効にしない / 解決済み — 著者・年・対象論文で区別し、2026年論文の数学的訂正には数えなかった。 | Crossrefの更新関係とzbMATH個別記録は再取得できていない。 |
| NQ-PQ-RECHECK-ARXIV | 関連情報あり | 1 | `NH-PQ-RECHECK-ARXIV`: 主張を無効にしない / 解決済み — 刊行版の定理16.2と定理1.1で次数の因子を確認し、正式版を維持した。 | 既知の版差を再確認した。全証明の再検証や訂正の不在の保証はしていない。 |

| 候補 | 採否 | 理由コード | 記録 |
|---|---|---|---|
| `10.1017/fmp.2026.10030` | 保留 | already-adopted, scope-preserved | 定理1.1の採用を維持し、枠付き接空間と障害空間の次元の制約を補った。 |
| `arXiv:2411.12661v2` | 保留 | different-conclusion, monitor-next-version | 修正版スタックの冪零完備化後の結論。利用箇所を確認し、査読と刊行を追う。 |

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
