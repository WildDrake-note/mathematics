# 出典・権利状態監査台帳

この台帳は、リポジトリ内の本文、図、表、問題、解答、コード、生成物を素材単位で監査し、公開可能性を確認するためのものです。数学的主張の根拠を記録する [SOURCES.md](SOURCES.md) と、リポジトリの独自部分に適用するMIT Licenseを収録する [LICENSE.md](LICENSE.md) とは役割を分けます。

現在の第三者素材区画、出典、適用条件、帰属、改変内容は、下の「第三者素材の許諾・引用区画」に正本から列挙します。

機械可読な正本は [metadata/rights.json](metadata/rights.json) です。このファイル全体は正本から決定的に作り、[scripts/validate_rights.ps1](scripts/validate_rights.ps1) で、全公開ファイルの登録、内容OID、第三者利用条件、問題・引用候補・画像・外部URL、要確認素材の公開分離を検証します。

要確認素材の本体はGitへ追加しません。調査中にローカル保存が必要な場合は、追跡対象外の quarantine/ に隔離し、台帳またはIssueにはURL、理由、必要な次作業だけを残します。

<!-- BEGIN GENERATED RIGHTS -->
最終監査日: 2026-08-30

## 判定

全追跡ファイルは公開可能な権利状態として登録されています。要確認素材の本体は0件です。

リポジトリの独自部分にはMIT Licenseが適用され、LEGAL-001に所有者の決定を記録しています。第三者素材区画には、MIT Licenseとは別に各ライセンス条件が適用されます。

## 集計

| 項目 | 件数 |
|---|---:|
| 監査対象ファイル | 225 |
| 自作を既定とするファイル | 225 |
| 利用許諾済みの埋込区画 | 8 |
| 適法な引用区画 | 0 |
| 要確認候補 | 0 |
| 問題・練習を含むファイル | 47 |
| Markdown引用枠の確認 | 23 |
| 追跡バイナリ素材 | 85 |
| 自作Mermaid図 | 1 |
| Markdown画像参照 | 85 |
| 外部URL参照の個別確認 | 610 |

## 来歴と制限資料の確認

- 導入コミット: 261637b、69296f2、0cd3584、3f9a876、15cd15d
- 来歴確認: git log --diff-filter=Aで全既存ファイルの導入を確認し、外部ファイルを履歴ごと取り込んだ形跡はなかった。本文・表・問題・コードの実質はファイル監査と埋込利用レコードで別途確認した。
- 限界: Git履歴だけでは未申告の第三者入力を完全には証明できないため、変更ごとのOID固定と人による差分確認を併用する。
- RESTRICTED-AHK-HODGE-CG-UNI023-BOOK-36: AnnalsのVersion of Recordと固定arXiv版の権利条件・版差を確認し、一般的な翻案・再配布許諾とは扱わなかった。査読済み主張、定理の前提、符号と係数絶対値の区別、版・訂正・撤回状態だけを独立照合し、文章、証明表現、定義の配列、図、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-ALAOGLU-WEAK-TOPOLOGIES-UNI019-BOOK-32: JSTOR公式記録の権利留保された原論文から、歴史的帰属、問題設定、適用範囲だけを確認した。原論文の文章、証明、記法、例、数式配置を複製・翻訳・現代語化せず、第32章の現代的な定式化、証明、説明、例、演習、解答を独立に作成した。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-ALON-SPENCER-PM4-UNI008-BOOK-21: 出版社刊行書とCopyrighted Material表示のある公式抜粋を権利留保資料として扱い、数学的事実、確率的手法の仮定、成立範囲だけを独立照合した。文章、証明、章構成、図、表、数値例、例題、演習、解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-ALON-SPENCER-PM4-UNI023-BOOK-36: WileyのCopyrighted Material表示と権利留保を確認した。数学的事実、確率空間・独立性・漸近範囲・計算モデルの仮定だけを独立照合し、文章、証明表現、図、表、例題、演習、解答を複製・翻訳・書換えしていない。資料の表現は使用していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-APOSTOL-IANT-UNI022-BOOK-35: Springerの権利留保された市販教科書について、出版社・所属機関の公式書誌から数学的事実、定義、定理の仮定、版、章・ページ範囲だけを独立照合した。文章、証明表現、章構成、数式配置、図、表、例題、演習、解答、TeXを複製・翻訳・書換えしていない。資料の表現は使用していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-APP001-RUN-LOG: 調査・設計・実装・監査・検証の経過を独自に要約した。第三者資料の文章、証明表現、数式配列、図、表、擬似code、例題、演習、解答、review本文を複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-ARROW-DEBREU-EQUILIBRIUM-APP001-BOOK-37: EconometricaのVersion of Record書誌と権利留保を確認した。歴史的主張、仮定、存在結論の射程だけを照合し、文章、証明表現、記号配列、図、表を複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-ASA-PVALUES-UNI006-BOOK-19: ASAと掲載誌が権利を留保する声明として、p値の定義と解釈原則だけを照合した。声明文、列挙順、説明、例、図、表を複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-ASTROM-MURRAY-FEEDBACK-APP001-BOOK-37: Princeton University Pressの書誌・権利表示とCaltechの著者公式公開条件を確認した。定義、rank条件、安定性の仮定だけを照合し、文章、証明表現、block図、表、例題、演習、解答を複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-ATIYAH-MACDONALD-ICA-UNI012-BOOK-25: Routledgeの権利留保資料として、数学的事実、定義、定理の仮定と適用範囲だけを独立照合した。第25章の説明順、文章、証明表現、例、反例、表、図、コード、独自96問、全96解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-AXLER-MIRA-UNI006-BOOK-19: CC BY-NC 4.0の非商用条件がある著者公開資料として、数学的事実と定理の仮定だけを照合した。文章、証明、図、例、問題、解答、コード、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-AXLER-UNI002-BOOK-15: 定義、定理の仮定、標準形の成立範囲だけを照合した。文章、証明表現、図、表、例題、問題、解答、TeXを転記・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-BEALS-WONG-SPECIAL-FUNCTIONS-UNI020-BOOK-33: Cambridge University Pressの権利留保された市販教科書から、数学的事実、定義、正規化、枝、パラメータの除外値、漸近式の有効セクター、章範囲だけを独立照合した。文章、証明表現、数式配置、章構成、図、表、数値表、例、問題、解答、TeXを複製・翻訳・書換えしていない。資料の表現は使用していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-BIRKHOFF-ABSTRACT-ALGEBRAS-UNI014-BOOK-27: Cambridge Philosophical Societyの権利留保された歴史的研究論文として、歴史的出典、当時の用語、定理の射程だけを照合した。現代的な説明、記号、証明、例、表、図、独自96問、全96解答、TeXは本書用に新規作成し、原論文の文章、証明表現、記号配置、章構成を複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-BONEH-SHOUP-CRYPTO-APP001-BOOK-37: 著者公式配布版の書誌と権利条件を確認した。安全性定義の区別と前提だけを照合し、文章、証明、攻撃例、図、表、算法、課題、解答、codeを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-BOTELHO-FA-UNI005-BOOK-18: 出版社の権利留保資料として、書誌、章範囲、定義、定理の仮定だけを照合した。文章、証明、図、表、例、問題、解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-BOTT-TU-DFAT-UNI017-BOOK-30: Springerの権利留保された市販教科書として、数学的事実、定義、定理の仮定、係数、自然性、適用範囲だけを独立照合した。第30章の文章、証明表現、章構成、図、表、例題、独自96問、全96解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-BOTT-TU-DFAT-UNI018-BOOK-31: Springerの権利留保された市販教科書から数学的事実、定義、定理の仮定、係数、次数、自然性だけを独立照合した。第31章の文章、証明表現、章構成、図、表、固定例、独自96問、全96解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-BOURBAKI-GT1-4-UNI015-BOOK-28: Springerの権利留保された市販専門書として、数学的事実、定義、定理の仮定、compactとquasi-compactの規約差だけを独立照合した。第28章の文章、定義文、証明表現、章構成、例、反例、問題、演習、解答、図、表、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-BOYD-VANDENBERGHE-CONVEX-APP001-BOOK-37: Cambridge University Pressの著作権表示と著者公式web公開を確認し、閲覧可能性を再利用許諾とは扱わなかった。定義、定理の仮定、保証範囲だけを照合し、文章、証明表現、図、表、例題、演習、解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-BOYD-VMLS-UNI002-BOOK-15: 応用的な見方と計算法の所在だけを照合した。文章、図、数値、表、アルゴリズム記述、例題、問題、解答を利用していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-BRENNER-SCOTT-FEM-UNI021-BOOK-34: Springerの権利留保された市販教科書から、数学的事実、連続性・強圧性・inf-sup条件、解の正則性、格子の形状正則性、近似誤差と追加誤差源だけを独立照合した。文章、証明表現、章構成、数式配置、図、表、例、演習、解答、TeXを複製・翻訳・書換えしていない。資料の表現は使用していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-BREZIS-FA-SOBOLEV-PDE-UNI019-BOOK-32: Springerの権利留保された市販教科書から、数学的事実、定義、定理の仮定、章範囲だけを独立照合した。第32章の説明順、文章、証明表現、図、表、例、反例、独自96問、全96解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-BURRIS-SANKAPPANAVAR-CUA-UNI014-BOOK-27: 著者が非営利教育目的の複製・配布・印刷だけを明示的に許可する権利留保資料として、数学的事実、定義、定理の仮定、訂正状態だけを独立照合した。許可を翻案・翻訳へ拡張解釈せず、第27章の文章、証明表現、章構成、例題、演習、解答、図、表、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-CANNAS-DA-SILVA-SYMPLECTIC-UNI018-BOOK-31: Springerの権利留保資料と、一般的なオープンライセンスを確認できないMIT公式公開PDFから、数学的事実、定義、定理の仮定、Hamilton・Poissonの符号規約だけを独立照合した。第31章の文章、証明表現、章構成、図、表、固定例、独自96問、全96解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-CCPV-SUBMOD-MATROID-UNI023-BOOK-36: SIAMのVersion of Recordと著者公式掲載PDFのunauthorized reproduction prohibited表示を確認し、閲覧可能性を再利用許諾とは扱わなかった。査読済み主張、非負・正規化・単調劣モジュラ性、oracleモデル、期待値保証、版・訂正・撤回状態だけを独立照合し、文章、証明表現、図、表、擬似コード、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-CHANDRASEKHARAN-ELLIPTIC-UNI020-BOOK-33: Springerの権利留保された市販教科書から、数学的事実、定義、周期・準周期性、零点・極、記法の規約差、版、章範囲だけを独立照合した。文章、証明表現、数式配置、章構成、図、表、例、問題、解答、TeXを複製・翻訳・書換えしていない。資料の表現は使用していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-CHEN-COMPUTABILITY-COMPLEXITY-UNI010-BOOK-23: MIT Press刊行の権利留保資料として、数学的事実、定義、適用範囲だけを独立照合した。決定不能性と計算量的困難、入力値と入力長、NP困難とNP完全を区別し、文章、証明表現、章構成、図、表、コード、例、演習、解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-CLAY-P-VS-NP-UNI010-BOOK-23: Clay Mathematics Instituteの公式ページとPDFを権利留保資料として扱い、P対NPが確認日時点の未解決一覧にあることと問題の形式的範囲だけを独立照合した。文章、公式問題記述、図、写真、例、TeXを複製・翻訳・書換えせず、第23章の定義、説明、例、演習、解答を独自に作成した。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-COHEN-NT1-UNI022-BOOK-35: Springerの権利留保された市販教科書と著者公式正誤情報から、数学的事実、定義、定理・算法の仮定、版、訂正箇所だけを独立照合した。文章、証明表現、章構成、数式配置、図、表、例題、演習、解答、算法、TeXを複製・翻訳・書換えしていない。資料の表現は使用していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-CONWAY-FA2-UNI019-BOOK-32: Springerの権利留保された市販教科書から、数学的事実、定義、定理の仮定、章範囲だけを独立照合した。第32章の説明順、文章、証明表現、章構成、図、表、例、反例、独自96問、全96解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-CONWAY-FOCV1-UNI020-BOOK-33: Springerの権利留保された市販教科書から、数学的事実、定義、定理の仮定、版・訂正刷、章範囲だけを独立照合した。文章、証明表現、章構成、図、表、例、問題、解答、TeXを複製・翻訳・書換えしていない。資料の表現は使用していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-COVER-THOMAS-EIT2-APP001-BOOK-37: Wileyの出版社書誌と権利留保を確認した。定義、仮定、定理の射程だけを照合し、文章、証明表現、図、表、例題、演習、解答を複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-CYGAN-PA-UNI023-BOOK-36: Springerの権利留保と著者公式電子版のpersonal use only表示を確認した。数学的事実、分解・算法の仮定、parameter依存性、版、訂正箇所だけを独立照合し、文章、証明表現、図、表、擬似コード、演習、解答を複製・翻訳・書換えしていない。資料の表現は使用していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-DIESTEL-GT6-UNI008-BOOK-21: オンライン閲覧用previewを含む出版社・著者公式の権利留保資料として、数学的事実、定義、定理の仮定、対象範囲だけを独立照合した。文章、証明、章構成、図、頂点配置、表、数値例、例題、演習、ヒント、解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-DIESTEL-GT6-UNI023-BOOK-36: Springerの権利留保と著者公式preview・course licenceの区別を確認した。数学的事実、有限性・グラフ種別・幅の規約、版、訂正状態だけを独立照合し、文章、証明表現、図、表、例題、演習、ヒントを複製・翻訳・書換えしていない。グラフ図も独自作成した。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-DURRETT-PTE5-UNI006-BOOK-19: 著者が個人利用向けに公開する権利留保資料として、数学的事実と定理の仮定だけを照合した。文章、証明、図、例、問題、解答、コード、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-DYATLOV-18-155-UNI019-BOOK-32: 一般的なオープンライセンスを確認できないMIT数学科・著者公式公開講義資料から、数学的事実、定義、定理の仮定、符号・正規化規約、講義範囲だけを独立照合した。公開閲覧を再利用許諾とみなさず、第32章の文章、証明表現、章構成、図、表、例、問題、解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-EISENBUD-CAAG-CORR-UNI012-BOOK-25: Springerの権利留保資料と著者公式訂正資料について、数学的事実、定義、主要仮定、訂正状態だけを独立照合した。閲覧可能性を再利用許諾と解釈せず、文章、証明表現、章構成、例題、演習、解答、図、表、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-ERICKSON-ALGORITHMS-UNI008-BOOK-21: 書籍本体がCC BY 4.0で利用可能であることを確認したが、本リポジトリではライセンス上利用可能な表現も実際には再利用・翻案していない。数学的事実、標準算法、正当性条件、計算量だけを独立照合し、文章、疑似コード、章構成、図、表、数値例、例題、演習、解答、コード、TeXを複製・翻訳・書換えしていないため、第21章はoriginalとして扱う。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-ETINGOF-ETAL-IRT-UNI011-BOOK-24: AMS刊行版は権利留保資料で、著者公式ページも公開PDFの非著者サイトへの再掲を認めない。閲覧可能性を再利用許諾と解釈せず、数学的事実、定義、定理の仮定、標数条件だけを独立照合した。第24章の文章、証明表現、章構成、例題、演習、図、表、解答、TeX、コードは独自作成し、複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-FLAJOLET-SEDGEWICK-AC-UNI023-BOOK-36: Cambridge University Pressと著者公式全文・正誤表のall rights reserved表示を確認し、無償閲覧を再利用許諾とは扱わなかった。数学的事実、解析接続領域、支配的特異点、尺度・Gamma条件、版、訂正箇所だけを独立照合し、文章、証明表現、比喩、図、表、例題、演習、解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-FORSTER-RIEMANN-SURFACES-UNI020-BOOK-33: Springerの権利留保された市販教科書と著者公式書誌から、数学的事実、定義、定理の仮定、訂正刷、章範囲だけを独立照合した。文章、証明表現、章構成、図、表、例、問題、解答、TeXを複製・翻訳・書換えしていない。資料の表現は使用していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-FUJISHIGE-SFO2-UNI023-BOOK-36: Elsevierの権利留保資料と著者公式目次・訂正ページから、数学的事実、定義、凸性、算法の仮定、版、訂正箇所だけを独立照合した。文章、証明表現、数式組版、図、算法、例題、演習、解答、TeXを複製・翻訳・書換えしていない。資料の表現は使用していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-GAP-REF-4-16-0-UNI011-BOOK-24: GAPコアを含む配布物の大部分がGPLv2であり、構成要素ごとに条件が異なることを確認した。公式マニュアルはRelease 4.16.0の仕様と停止しない可能性などの計算境界の照合だけに使用し、一般定理の証明代替とはしていない。第24章と独自PowerShell検算の文章、証明表現、例題、演習、図、表、解答、TeX、マニュアル記述、GAPコード、出力例は複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-GELFAND-NEUMARK-CSTAR-UNI019-BOOK-32: Math-Net.Ruがall rights reservedとする原論文から、歴史的帰属、問題設定、適用範囲だけを確認した。原論文の文章、証明、記法、例、数式配置を複製・翻訳・現代語化せず、第32章の現代的なCスター代数の定義、証明、例、演習、解答を独立に作成した。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-GELMAN-BDA3-UNI006-BOOK-19: 著者が非商用の個人利用に限定して公開する権利留保資料として、Bayes推論の定義、条件、適用範囲だけを照合した。文章、章構成、図、表、データ、例、問題、解答、コード、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-GLS-CFSG1-UNI011-BOOK-24: AMSの権利留保資料を分類定理の主張と射程の照合に限って使用し、同巻を分類証明の単独根拠にせず、証明の要約転載もしていない。有限単純群の分類を全有限群の同型分類へ拡張せず、拡大問題が残ることを独自に説明した。文章、証明表現、章構成、例題、演習、図、表、解答、TeX、コードは複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-GUILLEMIN-HAINE-DIFFERENTIAL-FORMS-UNI017-BOOK-30: MIT数学科公式公開の権利留保された講義草稿として、数学的事実、定義、定理の仮定、符号規約、講義範囲だけを独立照合した。公開閲覧を翻訳・改変・再配布の許諾とみなさず、第30章の文章、証明表現、章構成、図、表、例題、独自96問、全96解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-GUILLEMIN-POLLACK-DT-UNI017-BOOK-30: American Mathematical Societyが権利を留保する市販教科書として、数学的事実、定義、定理の仮定、符号規約、適用範囲だけを独立照合した。第30章の文章、証明表現、章構成、図、表、例題、独自96問、全96解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-HAIRER-GNI2-UNI007-BOOK-20: 出版社・大学公式リポジトリが権利を留保する専門書として、数学的事実、定義、性質の成立範囲だけを独立照合した。文章、章構成、証明、図、表、数値実験、コード、例題、演習、解答を複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-HARTOGS-1906-UNI020-BOOK-33: Springer・EuDML公式書誌に本文の一般的なオープンライセンス表示がないため、原論文を権利留保資料として扱った。歴史的帰属の確認に限定し、現代の定理文、次元、領域の仮定は現代的教科書で別途照合した。文章、証明表現、数式配置、図、例を複製・翻訳・現代語化していない。資料の表現は使用していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-HATCHER-ALGEBRAIC-TOPOLOGY-UNI004-BOOK-17: 非商用個人用コピー以外を権利留保する資料として、定義、定理の仮定、訂正状態だけを照合した。原文、証明表現、図、例、演習、TeXを複製・翻訳・改変利用していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-HATCHER-AT-UNI009-BOOK-22: 非商用の個人的利用に限る現行著作権表示を持つ著者公式継続訂正版を権利留保資料として扱い、数学的事実、定義、定理の仮定、係数と符号規約だけを独立照合した。文章、証明、章構成、図、例、演習、解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-HATCHER-AT-UNI016-BOOK-29: Cambridge University Pressの権利留保資料と著者公式継続訂正版として、数学的事実、定義、定理の仮定、版・訂正状態だけを独立照合した。非商用個人利用の限定的複製許諾を翻案・翻訳へ拡張せず、第29章の文章、証明表現、章構成、図、表、例題、独自96問、全96解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-HATCHER-POINT-SET-UNI004-BOOK-17: 明示的なオープンライセンスがない権利留保資料として、定義、定理の仮定、扱う範囲だけを照合した。文章、証明表現、章構成、図、例、問題、解答、TeXを転記・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-HERNAN-ROBINS-WHATIF-UNI006-BOOK-19: 著者が教育・研究目的に公開するものの著作権を留保する資料として、因果概念、識別条件、適用範囲だけを照合した。文章、章構成、因果図、データ、例、問題、解答、コード、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-HERRLICH-AC-UNI015-BOOK-28: Springerの権利留保された市販専門書として、選択原理間の含意・同値関係と定理の仮定だけを独立照合した。関係図、文章、証明表現、章構成、例、反例、問題、演習、解答、表、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-HUNTER-UNI001-BOOK-14: 定義と定理の所在、仮定、反例の妥当性だけを照合した。一文も転記・翻訳・書換えせず、章構成、証明表現、歴史記述、図、表、例、96問、全96解答は資料から利用していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-HUSEMOLLER-FIBRE-BUNDLES3-UNI018-BOOK-31: Springerの権利留保された市販教科書から数学的事実、定義、定理の仮定、版情報だけを独立照合した。第31章の文章、証明表現、章構成、図、表、固定例、独自96問、全96解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-ISAACS-CTFG-CORR-UNI011-BOOK-24: AMSの権利留保資料として、数学的事実、定義、定理の仮定、指標が与える情報と与えない情報だけを独立照合した。付録の指標表を含む文章、証明表現、章構成、例題、演習、図、表、解答、TeX、コードは複製・翻訳・書換えせず、第24章で独自作成した。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-JCGM-VIM3-BOOK-04: 項目番号・用語名・概念の所在だけを確認し、定義文の逐語訳・書換え・図の複製はない。本文は測定例から独立に説明している。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-JECH-SET-THEORY3-UNI010-BOOK-23: Springer-Verlag Berlin Heidelbergの権利留保資料として、数学的事実、定理の仮定、高度な独立性結果の位置付けだけを独立照合した。文章、証明表現、章構成、図、表、例、演習、解答、TeXを複製・翻訳・書換えせず、forcingや巨大基数の証明も要約転載していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-JUDSON-BEEZER-AATA-UNI011-BOOK-24: GNU FDL 1.2以降の著者公式資料であるが、GFDL表現をMIT本文へ混在させず、数学的事実、定義、定理の仮定と結論だけを独立照合した。自由群・群表示・語の問題の根拠には用いていない。第24章の文章、証明表現、章構成、例題、演習、図、表、解答、TeX、コードは独自作成し、複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-JUDSON-UNI003-BOOK-16: 定義、定理の仮定と結論、扱う範囲だけを照合した。文章、証明表現、章構成、図、表、例題、問題、解答、TeXを転記・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-JUDSON-UNI013-BOOK-26: GNU Free Documentation Licenseで公開された資料から、数学的事実、定義、定理の仮定、標準例の事実関係だけを独立照合した。第26章の説明順、文章、証明表現、数値例、反例、表、図、コード、独自96問、全96解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-KELLEY-GT-UNI015-BOOK-28: Doverの権利留保された市販教科書として、数学的事実、定義、定理の仮定、歴史的用語法、部分ネット規約だけを独立照合した。文章、定義文、証明表現、章構成、例、反例、問題、演習、解答、図、表、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-LAM-FCNR2-UNI014-BOOK-27: Springerの権利留保資料として、数学的事実、定義、定理の仮定、左右規約だけを独立照合した。第27章の説明順、文章、証明表現、固定例、反例、表、図、PowerShellコード、独自96問、全96解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-LEAN-REFERENCE-4-32-0-UNI010-BOOK-23: ReferenceソースとLean 4公式リポジトリのApache License 2.0を確認した。第23章の4行のmodus ponens断片は一般的な命題と証明項を示すため独自作成し、公式文書やリポジトリのコード、文章、図を複製・翻訳・書換えしていない。公式資料は機能、検査境界、安定版番号の事実照合だけに使用したため、第23章の断片をoriginalとして扱う。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-LEBL-BASIC-ANALYSIS-II-UNI005-BOOK-18: CC BY-SAまたはCC BY-NC-SA資料として、定義、仮定、成立範囲だけを独立照合した。文章、証明、章構成、図、例、問題、解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-LEBL-COMPLEX-UNI005-BOOK-18: CC BY-SAまたはCC BY-NC-SA資料として、定義、定理の仮定、成立範囲だけを独立照合した。文章、証明、章構成、図、例、問題、解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-LEBL-COMPLEX-UNI020-BOOK-33: CC BY-SA 4.0またはCC BY-NC-SA 4.0の著者公式資料から、数学的事実、定義、定理の仮定、成立範囲、版情報だけを独立照合した。継承・非営利条件をMIT License対象部分へ持ち込まず、文章、証明表現、章構成、図、例、問題、解答、TeXを複製・翻訳・書換えしていない。資料の表現は使用していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-LEBL-SCV-UNI020-BOOK-33: CC BY-SA 4.0またはCC BY-NC-SA 4.0の著者公式資料から、数学的事実、定義、定理の仮定、次元・連結性・正則性の成立範囲、版・訂正状態だけを独立照合した。継承・非営利条件をMIT License対象部分へ持ち込まず、文章、証明表現、章構成、数式配置、図、表、例、問題、解答、TeXを複製・翻訳・書換えしていない。資料の表現は使用していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-LEE-ITM2-UNI016-BOOK-29: Springerの権利留保された市販教科書と著者公式正誤表から、数学的事実、定義、定理の仮定、訂正状態だけを独立照合した。第29章の説明順、文章、証明表現、固定例、反例、比較表、図、PowerShellコード、独自96問、全96解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-LEE-RIEMANNIAN2-UNI009-BOOK-22: Springer刊行書と著者公式正誤表を権利留保資料として扱い、数学的事実、定義、定理の仮定、曲率の符号規約、訂正情報だけを独立照合した。文章、証明、章構成、図、表、例題、演習、解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-LEE-RIEMANNIAN2-UNI018-BOOK-31: Springerの権利留保された市販教科書と著者公式正誤表から、数学的事実、定義、定理の仮定、曲率の符号規約、訂正状態だけを独立照合した。第31章の文章、証明表現、章構成、図、表、固定例、独自96問、全96解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-LEE-SMOOTH2-UNI009-BOOK-22: Springer刊行書と著者公式正誤表を権利留保資料として扱い、数学的事実、定義、定理の仮定、符号規約、訂正情報だけを独立照合した。文章、証明、章構成、図、表、例題、演習、解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-LEE-SMOOTH2-UNI017-BOOK-30: Springerの権利留保された市販教科書と著者公式正誤表から、数学的事実、定義、定理の仮定、版・訂正状態だけを独立照合した。第30章の説明順、文章、証明表現、固定例、反例、比較表、図、PowerShellコード、独自96問、全96解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-LEE-SMOOTH2-UNI018-BOOK-31: Springerの権利留保された市販教科書と著者公式正誤表から、数学的事実、定義、定理の仮定、版・訂正状態だけを独立照合した。第31章の文章、証明表現、章構成、図、表、固定例、独自96問、全96解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-LEE-UNI004-BOOK-17: 出版社の権利留保資料と著者正誤表で、正式な定義、仮定、ページ範囲だけを照合した。文章、証明表現、図、例、問題、解答、TeXを転記・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-LEINSTER-BCT-V2-UNI010-BOOK-23: arXiv v2のCC BY-NC-SA 4.0と出版社刊行版の別個の権利を確認し、MIT本文へ同ライセンス表現を混在させず、定義、定理の仮定、分散、普遍性の適用範囲だけを独立照合した。文章、証明表現、章構成、比喩、図、表、例、演習、解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-LEVEQUE-FDM-UNI007-BOOK-20: 出版社が権利を留保する刊行書と著者公式補助ページとして、数学的事実、標準式、定理の仮定、適用範囲だけを独立照合した。文章、章構成、図、表、数値例、MATLABコード、演習、解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-LEVEQUE-FVM-UNI021-BOOK-34: Cambridge University Pressの権利留保された市販教科書と著者公式正誤情報から、数学的事実、保存形、数値流束、CFL・単調性・TVDの条件、弱解・エントロピー条件、版、訂正箇所だけを独立照合した。文章、証明表現、数式配置、図、表、算法記述、例、演習、解答、コード、TeXを複製・翻訳・書換えしていない。資料の表現は使用していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-MARKER-LOGIC-UNI010-BOOK-23: Springer Nature Switzerland AGの権利留保資料をOpen Logic Projectとは独立した照合資料として扱い、数学的事実、定義、定理の仮定、分野間の接続だけを確認した。文章、証明表現、章構成、図、表、例、演習、解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-MATSUMURA-CRT-UNI012-BOOK-25: Cambridge University Pressの権利留保資料として、数学的事実、定義、定理の有限生成・Noether性・局所性などの仮定と次数規約だけを独立照合した。文章、証明表現、章構成、例題、演習、解答、図、表、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-MAY-CCAT-UNI016-BOOK-29: 著者公式公開だがUniversity of Chicago Pressが権利を留保する資料として、数学的事実、定義、定理の仮定、適用範囲だけを独立照合した。閲覧可能性を翻訳・改変の許諾とみなさず、第29章の文章、証明表現、章構成、図、表、例題、独自96問、全96解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-MCCRIMMON-TJA-UNI014-BOOK-27: Springerの権利留保資料として、数学的事実、定義、恒等式、標数条件、成立範囲だけを独立照合した。第27章の文章、証明表現、章構成、比喩、固定例、反例、表、図、独自96問、全96解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-MILNE-ANT-UNI022-BOOK-35: 著者公式PDFの権利表示が、明示的許可なしに認める範囲を非商用の個人的利用のための紙のコピー1部としていることを確認し、権利留保資料として扱った。数学的事実、定義、定理の仮定、正規化、版、正誤表の訂正だけを独立照合した。文章、証明表現、章構成、数式配置、図、表、例、演習、解答、TeXを複製・翻訳・書換えしていない。資料の表現は使用していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-MILNE-FT510-UNI013-BOOK-26: CC BY-NC-SA 4.0で公開された資料から、数学的事実、定義、定理の仮定、成立範囲、訂正状態だけを独立照合した。非営利・継承条件をMIT本文へ持ち込まず、文章、証明表現、章構成、例題、演習、解答、図、表、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-MILNE-GT401-UNI011-BOOK-24: CC BY-NC-SA 4.0の著者公式資料として版と訂正状態を確認したが、非営利・表示・継承条件をMIT本文へ持ち込まず、数学的事実、定義、普遍性、定理の仮定と適用範囲だけを独立照合した。第24章の文章、証明表現、章構成、例題、演習、図、表、解答、TeX、コードは独自作成し、複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-MILNE-UNI003-BOOK-16: 定義、定理の仮定、成立範囲だけを照合した。文章、証明表現、図、表、例題、問題、解答、TeXを転記・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-MIT-OCW-18-706-UNI014-BOOK-27: MIT OpenCourseWareのCC BY-NC-SA 4.0公開資料として、数学的事実、定義、定理の仮定、左右規約だけを独立照合した。非営利・継承条件を本書のMIT License対象部分へ持ち込まず、第27章の説明順、文章、証明表現、固定例、反例、表、図、PowerShellコード、独自96問、全96解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-MIT-OCW-18-745-UNI014-BOOK-27: MIT OpenCourseWareのCC BY-NC-SA 4.0公開資料として、数学的事実、定義、定理の仮定、標数・有限次元性の条件だけを独立照合した。非営利・継承条件を本書のMIT License対象部分へ持ち込まず、文章、証明表現、章構成、例題、演習、解答、図、表、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-MIT-OCW-18-745-UNI018-BOOK-31: MIT OpenCourseWareのCC BY-NC-SA 4.0公開資料から数学的事実、定義、定理の仮定だけを独立照合した。非営利・継承条件を本書のMIT License対象部分へ持ち込まず、文章、証明表現、章構成、例題、演習、解答、図、表、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-MIT-OCW-18785-UNI022-BOOK-35: MIT OCWのCC BY-NC-SA 4.0表示と第三者資料の別条件を確認した。本書の独自部分へ非営利・継承条件を持ち込まないため、ライセンス素材の複製・翻案は行わず、数学的事実、規約、仮定、講義日付だけを独立照合した。文章、証明表現、章構成、数式配置、図、表、例題、問題、解答、TeXを複製・翻訳・書換えしていない。OCW資料の表現は使用していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-MIT-OCW-18905-UNI016-BOOK-29: MIT OpenCourseWareのCC BY-NC-SA 4.0公開資料として、講義範囲、数学的事実、定理の仮定、適用範囲だけを独立照合した。BY・NC・SA素材をMIT License対象本文へ混在させず、講義文、証明表現、図、表、例、問題、演習、解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-MIT-OCW-18906-UNI016-BOOK-29: MIT OpenCourseWareのCC BY-NC-SA 4.0公開資料として、数学的事実、定義、定理の仮定、後続範囲だけを独立照合した。BY・NC・SA素材をMIT License対象本文へ混在させず、講義文、証明表現、図、表、例、問題、演習、解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-MIT-OCW-COMPLEX-UNI005-BOOK-18: CC BY-NC-SA講義資料として、定義、定理の仮定、講義範囲だけを独立照合した。文章、証明、図、例題、問題、解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-MIT-OCW-CONTINUUM-APP001-BOOK-37: MIT OCWのCC BY-NC-SA 4.0条件を確認し、科目範囲と標準的方程式の仮定だけを照合した。文章、講義構成、図、表、数式配列、課題、解答を複製・翻訳・改変していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-MIT-OCW-ELECTROMAGNETISM-APP001-BOOK-37: MIT OCWのCC BY-NC-SA 4.0条件を確認し、定義、単位、方程式の前提だけを照合した。文章、講義構成、図、表、数式配列、例題、課題、解答を複製・翻訳・改変していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-MIT-OCW-FUNCTIONAL-UNI005-BOOK-18: CC BY-NC-SA講義資料として、定義、仮定、成立範囲だけを独立照合した。文章、証明、章構成、例、問題、解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-MIT-OCW-FUNCTIONAL-UNI019-BOOK-32: MIT OpenCourseWareのCC BY-NC-SA 4.0講義資料から、数学的事実、定義、定理の仮定、講義範囲だけを独立照合した。非営利・継承条件を本書のMIT License対象部分へ持ち込まず、第32章の文章、証明表現、章構成、例、比較表、独自96問、全96解答、TeXを複製・翻訳・書換えしていない。一般のFredholm作用素、弱スター位相、Banach--Alaoglu、非有界作用素の根拠には使用していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-MIT-OCW-GR-APP001-BOOK-37: MIT OCWのCC BY-NC-SA 4.0条件を確認し、対象と方程式の幾何学的役割だけを照合した。文章、講義構成、図、表、数式配列、課題、解答を複製・翻訳・改変していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-MIT-OCW-MULTIVARIABLE-UNI005-BOOK-18: CC BY-NC-SA講義資料として、講義範囲と数学的事実だけを独立照合した。文章、講義構成、動画、図、問題、解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-MIT-OCW-OPTIMAL-CONTROL-APP001-BOOK-37: MIT OCWのCC BY-NC-SA 4.0条件を確認し、MIT Licenseで公開する本書へ教材表現を移植していない。科目範囲と数学的条件だけを照合し、文章、講義構成、図、表、数式配列、課題、解答を複製・翻訳・改変していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-MIT-OCW-QUANTUM-APP001-BOOK-37: MIT OCWのCC BY-NC-SA 4.0条件を確認し、標準的公理と正規化条件だけを照合した。文章、講義構成、図、表、数式配列、例題、課題、解答を複製・翻訳・改変していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-MIT-OCW-SIR-APP001-BOOK-37: MIT OCWのCC BY-NC-SA 4.0条件を確認し、方程式、保存量、閾値の前提だけを照合した。文章、講義構成、図、表、数式配列、例題、課題、解答を複製・翻訳・改変していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-MIT-OCW-STATISTICS-UNI006-BOOK-19: CC BY-NC-SA 4.0の非商用・継承条件がある講義資料として、数学的事実、定義、定理の仮定だけを照合した。文章、スライド構成、証明、図、例、問題、解答、コード、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-MIT-OCW-STATMECH-APP001-BOOK-37: MIT OCWのCC BY-NC-SA 4.0条件を確認し、定義、正規化、適用条件だけを照合した。文章、講義構成、図、表、数式配列、例題、課題、解答を複製・翻訳・改変していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-MIT-OCW-TOPOLOGY-UNI004-BOOK-17: CC BY-NC-SAの講義資料は内容選択と仮定・反例の独立照合だけに用いた。文章、証明、反例の表現、図、問題を複製・翻訳・改変利用せず、市販教科書本文をOCW素材として扱っていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-MIT-OCW-TOPOLOGY-UNI015-BOOK-28: MIT OpenCourseWareのCC BY-NC-SA 4.0公開資料として、講義範囲、数学的事実、定理の仮定、選択公理の使用箇所だけを独立照合した。非営利・継承条件を本書のMIT License対象部分へ持ち込まず、補助ノートの文章、証明表現、反例の表現、図、例、問題、演習、解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-MIT-OCW-UNI002-BOOK-15: 数値計算上の注意と用語の使い分けだけを照合した。講義文章、配布PDF、ノートブック、図、問題、解答を転載・翻訳・改変利用していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-MONTEL-1907-UNI020-BOOK-33: NUMDAMの書誌メタデータはCC0だが、電子化全文は再利用許諾の譲渡を意味しないため権利留保資料として扱った。原論文は歴史的帰属の確認に限定し、現代の定理文と仮定は現代的教科書で別途照合した。文章、証明表現、数式配置、図、例を複製・翻訳・現代語化していない。資料の表現は使用していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-MONTGOMERY-VAUGHAN-MNT1-UNI022-BOOK-35: Cambridge University Pressの権利留保された市販教科書と著者・出版社の公式正誤情報から、数学的事実、収束域、解析的仮定、定理の射程、版、訂正箇所だけを独立照合した。文章、証明表現、数式配置、図、表、例題、演習、解答、TeXを複製・翻訳・書換えしていない。資料の表現は使用していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-MORRIS-UNI004-BOOK-17: 複製禁止を表示する権利留保資料として、規約差と数学的事実の確認だけに用いた。原文、章構成、証明、図、例、演習、解答を転記・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-MORRIS-UNI015-BOOK-28: 著者公式公開だが権利留保された資料として、数学的事実、定義、定理の仮定、分離公理の規約だけを独立照合した。第28章の文章、定義文、証明表現、章構成、例、反例、問題、演習、解答、図、表、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-MUNKRES-KRANTZ-PARKS-EAT2-UNI016-BOOK-29: Chapman & Hall/CRCの権利留保された市販教科書として、数学的事実、定義、定理の仮定、三種のホモロジーの比較範囲だけを独立照合した。第29章の文章、証明表現、章構成、図、表、例題、独自96問、全96解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-MUNKRES-TOPOLOGY2-UNI015-BOOK-28: Pearsonの権利留保された市販教科書として、数学的事実、定義、定理の仮定、用語規約、MIT公開の正誤情報だけを独立照合した。第28章の説明順、文章、証明表現、固定例、反例、表、図、PowerShellコード、独自96問、全96解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-MURRAY-MATH-BIO-APP001-BOOK-37: Springerの出版社書誌と権利留保を確認した。方程式、正値性、平衡、dimensionless parameter、pattern条件の射程だけを照合し、文章、導出、図、表、例題、演習、解答を複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-NIST-DLMF-UNI020-BOOK-33: NISTがサイト上の全資料を所有し、研究・教育目的の限定的な複製と内部配布だけを認める権利表示を確認し、権利留保資料として扱った。定義域、枝、正規化、パラメータ条件、特異点、漸近式の有効セクターを独立照合した。解説文、証明表現、数式配置、表、図、数値表、コード、TeXを複製・翻訳・書換えしていない。DLMFの表現は使用していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-NIST-DLMF-UNI021-BOOK-34: NISTの権利表示を確認して権利留保資料として扱い、数学的事実、定義域、重み、正規化、添字、漸化式、零点と求積公式の条件だけを独立照合した。解説文、証明表現、数式配置、表、図、数値表、コード、TeXを複製・翻訳・書換えしていない。DLMFの表現は使用していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-NIST-DLMF-UNI022-BOOK-35: NISTがサイト上の全資料を所有し、研究・教育目的の限定的な複製と内部配布だけを認める権利表示を確認し、権利留保資料として扱った。定義域、極、零点、関数等式、指標の条件、標準記法、現行版の訂正状態だけを独立照合した。解説文、証明表現、数式配置、表、図、数値表、コード、TeXを複製・翻訳・書換えしていない。DLMFの表現は使用していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-NIST-PQC-STANDARDS-APP001-BOOK-37: NISTの公式project・FIPS文書と米国政府著作物の扱いを確認した。標準名、公開日、status、訂正注記などの事実だけを要約し、規格本文、表、parameter表、図、algorithm記述を複製・翻訳・書換えしていない。商標や第三者素材の再利用もない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-OPENLOGIC-IC-UNI010-BOOK-23: 本文CC BY 4.0、表紙画像CC BY-NC 4.0の公式継続更新資料であることを確認したが、参照と独立照合だけに使用した。版ごとに異なる無矛盾性条件、実効的公理化、算術表現力、標準的証明述語の条件を照合し、文章、証明表現、章構成、比喩、図、表、コード、例、演習、解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-OPENLOGIC-SET-THEORY-UNI010-BOOK-23: 本文CC BY 4.0、表紙画像CC BY-NC 4.0の公式継続更新資料であることを確認したが、参照と独立照合だけに使用した。集合と真のクラス、公理と公理図式、独立性と偽の区別を照合し、文章、証明表現、章構成、比喩、図、表、例、演習、解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-OPENLOGIC-SLC-UNI010-BOOK-23: 本文CC BY 4.0、表紙画像CC BY-NC 4.0の公式継続更新資料であることを確認したが、本リポジトリでは許諾された表現も再利用・翻案していない。数学的事実、定義、定理の仮定、適用範囲だけを独立照合し、文章、証明表現、章構成、比喩、図、表、コード、例、演習、解答、TeXを複製・翻訳・書換えしていないため、第23章はoriginalとして扱う。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-OSBORNE-IGT-APP001-BOOK-37: Oxford University Pressの書誌と、出版社のpermissionにより著者ページで公開されたsample chapterの利用条件を確認した。全巻のopen-access電子版とは扱わない。定義、存在主張、有限gameの仮定だけを照合し、文章、payoff例、図、表、証明、演習、解答を複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-OSBORNE-RUBINSTEIN-MICRO-APP001-BOOK-37: Open Book PublishersのCC BY-NC-ND 4.0条件を確認し、非営利・改変禁止条件をMIT本文へ持ち込んでいない。数学的事実と仮定だけを照合し、文章、説明順、図、表、例、演習、解答を複製・翻訳・改変していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-OVALL-NUMERICAL-MATHEMATICS-UNI021-BOOK-34: SIAMの権利留保された市販教科書と著者公式正誤情報から、数学的事実、定義、定理・収束評価の仮定、版、訂正箇所だけを独立照合した。文章、証明表現、章構成、数式配置、図、表、算法記述、例、演習、解答、TeX、コードを複製・翻訳・書換えしていない。資料の表現は使用していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-OXLEY-MATROID2-UNI023-BOOK-36: Oxford University Pressのall rights reserved表示と著者公式正誤表を確認し、権利留保資料として扱った。数学的事実、定義、定理の仮定、標準記法、版、訂正箇所だけを独立照合した。文章、証明表現、章構成、数式配置、図、表、例題、演習、解答、TeXを複製・翻訳・書換えしていない。資料の表現は使用していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-RANSFORD-POTENTIAL-UNI020-BOOK-33: Cambridge University Pressの権利留保された市販教科書から、数学的事実、定義、定理の仮定、符号規約、境界正則性、章範囲だけを独立照合した。文章、証明表現、章構成、図、表、例、問題、解答、TeXを複製・翻訳・書換えしていない。資料の表現は使用していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-RES001-BOOK-92: 対象、全仮定、結論、証明の役割分担、未解決境界、後続研究、書誌・刊行状態だけを照合し、説明順序と日本語表現を独立に構成した。外部資料の文章、証明表現、数式配列、図、表、キーワード、レビュー出力を複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-RES001-RESEARCH-CARD-LEDGER: 機械可読な独自正本から決定的に生成した日本語台帳であり、外部資料からは事実、数学的主張の内容、状態、位置づけだけを照合した。第三者の文章、証明表現、数式配置、図、表、レビュー出力を複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-RES001-RESEARCH-CARD-METADATA: 書誌事実、版・査読状態、数学的対象・仮定・結論・限界・証明骨格・後続研究の位置づけだけを照合し、日本語の構造化データとして独自に再構成した。論文、manuscript、データベース、リポジトリの文章、証明表現、数式配列、図、表、レビュー出力を複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-RES001-RUN-LOG: 調査手順、検索式、採否判断、数学的主張、限界、再確認計画を独自に記録した。第三者資料の文章、証明表現、数式配列、図、表、レビュー本文、検索結果一覧を複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-RES010-BOOK-92: 対象、仮定、結論、比較する指数、証明の役割分担、未解決境界、版・査読状態だけを照合し、説明順、例、注意、演習7問、全解答を独立に構成した。外部資料の文章、証明表現、数式配列、図、表、問題、解答を複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-RES010-RESEARCH-CARD-LEDGER: 機械可読な独自正本から生成した日本語台帳である。外部資料からは事実と数学的主張の内容だけを照合し、第三者の文章、証明表現、数式配置、図、表、レビュー出力を複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-RES010-RESEARCH-CARD-METADATA: 書誌、版・査読状態、数学的対象、量化、仮定、結論、比較範囲、限界、証明の役割分担、後続研究の位置づけだけを照合し、独自の日本語構造化データとして再構成した。外部資料の文章、証明表現、数式配列、図、表、要旨、データ出力を複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-RES010-RUN-LOG: 調査手順、検索式、採否判断、数学的主張、誇張回避、版差、再確認計画を独自に記録した。第三者資料の文章、証明表現、数式配列、図、表、レビュー本文、検索結果一覧を複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-ROTMAN-GROUPS4-UNI011-BOOK-24: Springerの権利留保資料として、数学的事実、定義、定理の仮定、有限生成・有限表示・有限群の区別、一般の語の問題の非決定可能性だけを独立照合した。第24章の文章、証明表現、章構成、例題、演習、図、表、解答、TeX、コードは独自作成し、複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-ROTMAN-IHA2-UNI012-BOOK-25: Springerの権利留保資料として、Weibelから独立して数学的事実、定義、定理の仮定、鎖・余鎖の次数と符号、左・右導来の向きだけを照合した。文章、証明表現、章構成、例題、演習、解答、図、表、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-RSA-PUBLIC-KEY-APP001-BOOK-37: ACMのVersion of Recordと著者公式掲載版を確認した。合同算術による正当性と歴史的主張だけを照合し、文章、構成説明、図、表、例、数式配列、codeを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-SAAD-ITERATIVE-METHODS-UNI021-BOOK-34: SIAMの権利留保された市販教科書、著者公式電子版・正誤情報から、数学的事実、算法が必要とする対称性・正定値性、収束評価、前処理、停止条件、版、訂正箇所だけを独立照合した。文章、証明表現、算法記述、数式配置、図、表、例、演習、解答、コード、TeXを複製・翻訳・書換えしていない。資料の表現は使用していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-SCHMUDGEN-UNBOUNDED-UNI019-BOOK-32: Springerの権利留保された市販教科書第1版から、数学的事実、定義、定理の仮定、章範囲だけを独立照合した。2026-07-25時点で未刊の第2版は根拠に用いず、第32章の文章、証明表現、章構成、図、表、例、問題、解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-SCHRIJVER-CO-APP001-BOOK-37: Springerの権利留保、著者公式前付・正誤表を確認した。数学的事実、有限性、整数性、行列条件、版・訂正状態だけを照合し、文章、証明表現、図、表、算法記述、例題、演習、解答を複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-SCHRIJVER-CO-UNI023-BOOK-36: Springerの権利留保された専門書と著者公式目次・正誤表から、数学的事実、定義、定理・算法の仮定、版、訂正箇所だけを独立照合した。文章、証明表現、図、表、算法、例題、演習、解答を複製・翻訳・書換えしていない。資料の表現は使用していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-SERRE-LRFG-UNI011-BOOK-24: Springerの権利留保資料として、数学的事実、定義、定理の仮定、複素表現論とBrauer理論の適用範囲だけを独立照合した。第24章の文章、証明表現、章構成、例題、演習、図、表、解答、TeX、コードは独自作成し、複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-SHANNON-COMMUNICATION-APP001-BOOK-37: Nokia Bell Labsの公式書誌と固定論文を確認した。歴史的定義、定理の量化と漸近的射程だけを照合し、文章、導出、図、表、例、数式配置を複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-SHARIFI-UNI003-BOOK-16: 版・ライセンスが明示されない権利留保資料として、定義と定理の独立照合に限った。一文も引用・翻訳せず、文章、証明、例、図、表、問題、解答を利用していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-STACKS-ED88FF78-FIELDS-UNI013-BOOK-26: GNU Free Documentation License 1.2またはそれ以降の公式資料として、版ハッシュ、恒久タグ、数学的事実、定義、仮定、規約、Kummer節の訂正履歴だけを独立照合した。GFDL表現をMIT本文へ混在させず、文章、証明表現、章構成、例、演習、解答、図、表、TeX、ソースコードを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-STACKS-ED88FF78-UNI012-BOOK-25: GNU Free Documentation License 1.2またはそれ以降の公式資料として、版ハッシュ、恒久タグ、数学的事実、定義、仮定、規約だけを独立照合した。GFDL表現をMIT本文へ混在させず、文章、証明表現、章構成、例、演習、解答、図、表、TeX、ソースコードを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-STACKS-UNI003-BOOK-16: 恒久タグで事実と規約を独立照合し、非可換環の単独根拠には使わなかった。文章、証明、章構成、図、表、例、問題、TeXを転記・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-STACKS-UNI009-BOOK-22: GNU FDL 1.2以降の公式資料であるが、GFDL表現をMIT本文へ混在させず、恒久タグにある数学的事実、定義、仮定だけを独立照合した。文章、証明、章構成、図、表、例、演習、TeXを複製・翻訳・書換えしていないため、第22章はoriginalとして扱う。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-STANLEY-EC1-UNI008-BOOK-21: オープンライセンス表示のない出版社刊行書、著者公式刊行前原稿、正誤表を権利留保資料として扱い、数学的事実、定理の仮定、成立範囲、正誤情報だけを独立照合した。文章、証明、章構成、図、表、数値例、例題、演習、解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-STANLEY-EC1-UNI023-BOOK-36: Cambridge University Pressの権利留保資料と著者公式原稿・正誤表から、数学的事実、定理の条件、行列規約、版、訂正箇所だけを独立照合した。定義文、証明表現、数式配置、表、図、例題、演習、解答を複製・翻訳・書換えしていない。資料の表現は使用していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-STANLEY-EC2-UNI008-BOOK-21: オープンライセンス表示のないCambridge刊行書、著者公式目次、正誤表、出版社previewを権利留保資料として扱い、数学的事実、定理の仮定、成立範囲、正誤情報だけを独立照合した。第21章とUNI-008実行記録では文章、証明、章構成、図、表、数値例、例題、演習、解答、TeXを複製・翻訳・書換えしておらず、実際の表現再利用はない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-STANLEY-EC2-UNI023-BOOK-36: Cambridge University Pressの権利留保資料と著者公式目次・正誤表から、数学的事実、係数体・標数・閉包性の条件、版、訂正箇所だけを独立照合した。文章、証明表現、図、表、例題、演習、解答を複製・翻訳・書換えしていない。資料の表現は使用していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-STEIN-ENT-UNI008-BOOK-21: 無料閲覧可能だが明示的なオープンライセンスを確認できない著者公式改訂電子版と出版社刊行書を権利留保資料として扱い、数学的事実、標準算法、定理の仮定、成立範囲だけを独立照合した。文章、証明、章構成、図、表、Sageコード、数値例、例題、演習、解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-STRUNG-CSTAR-UNI019-BOOK-32: Birkhäuser・Springerの権利留保された市販教科書から、数学的事実、定義、定理の仮定、章範囲だけを独立照合した。後半の分類理論は確認範囲外とし、第32章の文章、証明表現、章構成、図、表、例、問題、解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-TESCHL-ODEDS-UNI007-BOOK-20: 個人利用に限定された著者公式電子版を権利留保資料として扱い、数学的事実、定義、定理の仮定、成立範囲だけを独立照合した。文章、証明、章構成、図、表、例題、演習、解答、コード、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-TESCHL-PDE-UNI007-BOOK-20: 再配布を認めない著者公式刊行準備稿を権利留保資料として扱い、数学的事実、定義、古典解での仮定と成立範囲だけを独立照合した。文章、証明、章構成、図、表、例題、問題、解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-TREFETHEN-ATAP-UNI021-BOOK-34: SIAMの権利留保された市販教科書と著者公式正誤情報から、数学的事実、定義、ノルム・区間・重み・滑らかさの仮定、版、訂正箇所だけを独立照合した。文章、証明表現、章構成、数式配置、図、表、例、演習、解答、MATLABコード、TeXを複製・翻訳・書換えしていない。資料の表現は使用していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-TU-DIFFERENTIAL-GEOMETRY-UNI018-BOOK-31: Springerの権利留保された市販教科書から数学的事実、定義、定理の仮定、接続と曲率の符号規約だけを独立照合した。第31章の文章、証明表現、章構成、図、表、固定例、独自96問、全96解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-UNI023-RUN-LOG: 調査・設計・実装・監査・検証の経過を独自に要約した。第三者資料の文章、証明表現、数式配列、図、表、擬似コード、例題、演習、解答、レビュー本文を複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-VAKIL-RISING-SEA-UNI009-BOOK-22: Princeton University Press刊行のAll Rights Reserved資料と著者公式正誤情報を権利留保資料として扱い、数学的事実、定義、定理の仮定、用語の範囲だけを独立照合した。文章、証明、比喩、章構成、図、表、例題、演習、解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-VERFURTH-APOSTERIORI-UNI021-BOOK-34: Oxford University Pressの権利留保された専門書から、数学的事実、推定量の種類、信頼性・効率性の向きと仮定、局所・大域量、data oscillation、適応算法の条件だけを独立照合した。文章、証明表現、数式配置、図、表、例、演習、解答、TeXを複製・翻訳・書換えしていない。資料の表現は使用していない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-WASSERMAN-ALL-STATISTICS-UNI006-BOOK-19: 出版社が権利を留保する刊行書と著者公開正誤表として、数学的事実、定義、定理の仮定だけを照合した。文章、証明、図、例、問題、解答、コード、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-WEBB-FGRT-UNI011-BOOK-24: Cambridge University Press刊行版と一般的なオープンライセンスを確認できない著者公式原稿を権利留保資料として扱い、数学的事実、定義、定理の仮定、通常表現論とモジュラー表現論の境界だけを独立照合した。付録の指標表を含む文章、証明表現、章構成、例題、演習、図、表、解答、TeX、コードは複製・翻訳・書換えせず、第24章で独自作成した。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-WEIBEL-IHA-CORR-UNI012-BOOK-25: Cambridge University Pressの権利留保資料と著者公式訂正一覧について、数学的事実、定義、定理の仮定、次数規約、訂正状態だけを独立照合した。文章、証明表現、章構成、例題、演習、解答、図、表、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-WILF-GF2-UNI008-BOOK-21: 教育目的の限定的複製条件を持つものの一般的なオープンライセンスではない著者公式Internet Editionを権利留保資料として扱い、数学的事実、標準恒等式、定理の仮定、適用範囲だけを独立照合した。文章、証明、比喩、章構成、図、表、数値例、例題、演習、解答、TeXを複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。
- RESTRICTED-WILLIAMSON-SHMOYS-DAA-UNI023-BOOK-36: Cambridge University Pressと著者公式電子版のall rights reservedおよび個人利用1部の条件を確認し、権利留保資料として扱った。定義、保証の向き、算法の仮定、歴史的範囲だけを独立照合し、文章、証明表現、図、表、擬似コード、例題、演習、解答を複製・翻訳・書換えしていない。 / 判定: 第三者表現の複製・翻訳なし。

## 四つの権利分類

| ID | 日本語 | 判定基準 |
|---|---|---|
| original | 自作 | 本リポジトリ用に新たに作成し、第三者の表現を複製していない。 |
| quotation | 適法な引用 | 引用部分を区別し、必要性、主従関係、出典表示など適用される引用要件を個別に確認した。 |
| permission | 利用許諾済み | 第三者素材を明示されたライセンスまたは個別許諾の条件に従って利用している。 |
| needs-review | 要確認 | 出所、権利者、利用条件または必要な表示を確認できず、公開対象へ取り込めない。 |

## 全ファイル監査

| パス | 素材種別 | 既定分類 | 出典ID | 埋込区画 | 内容確認 |
|---|---|---|---|---|---|
| [.github/ISSUE_TEMPLATE/content.yml](.github/ISSUE_TEMPLATE/content.yml) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [.github/ISSUE_TEMPLATE/research.yml](.github/ISSUE_TEMPLATE/research.yml) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [.github/pull_request_template.md](.github/pull_request_template.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [.gitignore](.gitignore) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [BACKLOG.md](BACKLOG.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [book.toml](book.toml) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [book/00-読み方.md](book/00-読み方.md) | book-text、examples、problems、answers、tables | 自作 |  |  | Git blob OID確認済み |
| [book/01-数えるということ.md](book/01-数えるということ.md) | book-text、examples、problems、answers、tables | 自作 | SRC-MEXT-2017-ELEMENTARY-CURRICULUM<br>SRC-MEXT-2017-ELEMENTARY-MATH<br>SRC-MEXT-2026-WEB-TERMS |  | Git blob OID確認済み |
| [book/02-たし算とひき算.md](book/02-たし算とひき算.md) | book-text、examples、problems、answers、tables | 自作 | SRC-MEXT-2017-ELEMENTARY-CURRICULUM<br>SRC-MEXT-2017-ELEMENTARY-MATH<br>SRC-MEXT-2026-WEB-TERMS |  | Git blob OID確認済み |
| [book/03-かけ算とわり算.md](book/03-かけ算とわり算.md) | book-text、examples、problems、answers、tables | 自作 | SRC-MEXT-2017-ELEMENTARY-CURRICULUM<br>SRC-MEXT-2017-ELEMENTARY-MATH<br>SRC-MEXT-2026-WEB-TERMS |  | Git blob OID確認済み |
| [book/04-形と測定.md](book/04-形と測定.md) | book-text、examples、problems、answers、tables | 自作 | SRC-MEXT-2017-ELEMENTARY-CURRICULUM<br>SRC-MEXT-2017-ELEMENTARY-MATH<br>SRC-MEXT-2026-WEB-TERMS<br>SRC-BIPM-2026-SI-9-401<br>SRC-JCGM-2012-VIM3 |  | Git blob OID確認済み |
| [book/05A-負の数と数直線.md](book/05A-負の数と数直線.md) | book-text、examples、problems、answers、tables | 自作 | SRC-MEXT-2017-JUNIOR-CURRICULUM<br>SRC-MEXT-2017-JUNIOR-MATH<br>SRC-MEXT-2018-HIGH-CURRICULUM<br>SRC-MEXT-2018-HIGH-MATH<br>SRC-MEXT-2026-WEB-TERMS |  | Git blob OID確認済み |
| [book/05B-量・図形・変化・データ.md](book/05B-量・図形・変化・データ.md) | book-text、examples、problems、answers、tables | 自作 | SRC-MEXT-2017-ELEMENTARY-CURRICULUM<br>SRC-MEXT-2017-ELEMENTARY-MATH<br>SRC-MEXT-2026-WEB-TERMS<br>SRC-BIPM-2026-SI-9-401 |  | Git blob OID確認済み |
| [book/05-分ける・比べる・割合.md](book/05-分ける・比べる・割合.md) | book-text、examples、problems、answers、tables | 自作 | SRC-MEXT-2017-ELEMENTARY-CURRICULUM<br>SRC-MEXT-2017-ELEMENTARY-MATH<br>SRC-MEXT-2026-WEB-TERMS |  | Git blob OID確認済み |
| [book/06-規則と未知数.md](book/06-規則と未知数.md) | book-text、examples、problems、answers、tables | 自作 | SRC-MEXT-2017-JUNIOR-CURRICULUM<br>SRC-MEXT-2017-JUNIOR-MATH<br>SRC-MEXT-2018-HIGH-CURRICULUM<br>SRC-MEXT-2018-HIGH-MATH<br>SRC-MEXT-2026-WEB-TERMS |  | Git blob OID確認済み |
| [book/07-論理と証明.md](book/07-論理と証明.md) | book-text、proofs、examples、problems、answers、tables | 自作 | SRC-MEXT-2018-HIGH-CURRICULUM<br>SRC-MEXT-2018-HIGH-MATH<br>SRC-MEXT-2026-WEB-TERMS |  | Git blob OID確認済み |
| [book/08-集合と写像.md](book/08-集合と写像.md) | book-text、proofs、examples、problems、answers、tables | 自作 | SRC-MEXT-2018-HIGH-CURRICULUM<br>SRC-MEXT-2018-HIGH-MATH<br>SRC-MEXT-2026-WEB-TERMS |  | Git blob OID確認済み |
| [book/09-座標・関数・変化.md](book/09-座標・関数・変化.md) | book-text、proofs、examples、problems、answers、tables | 自作 | SRC-MEXT-2017-JUNIOR-CURRICULUM<br>SRC-MEXT-2017-JUNIOR-MATH<br>SRC-MEXT-2018-HIGH-CURRICULUM<br>SRC-MEXT-2018-HIGH-MATH<br>SRC-MEXT-2026-WEB-TERMS |  | Git blob OID確認済み |
| [book/10A-作図とユークリッド幾何.md](book/10A-作図とユークリッド幾何.md) | book-text、proofs、examples、problems、answers、tables | 自作 | SRC-MEXT-2017-JUNIOR-CURRICULUM<br>SRC-MEXT-2017-JUNIOR-MATH<br>SRC-MEXT-2018-HIGH-CURRICULUM<br>SRC-MEXT-2018-HIGH-MATH<br>SRC-MEXT-2026-WEB-TERMS |  | Git blob OID確認済み |
| [book/10B-多項式・複素数・数列.md](book/10B-多項式・複素数・数列.md) | book-text、proofs、examples、problems、answers、tables | 自作 | SRC-MEXT-2018-HIGH-CURRICULUM<br>SRC-MEXT-2018-HIGH-MATH<br>SRC-MEXT-2026-WEB-TERMS |  | Git blob OID確認済み |
| [book/10C-三角・指数・対数関数.md](book/10C-三角・指数・対数関数.md) | book-text、proofs、examples、problems、answers、tables | 自作 | SRC-MEXT-2018-HIGH-CURRICULUM<br>SRC-MEXT-2018-HIGH-MATH<br>SRC-MEXT-2026-WEB-TERMS |  | Git blob OID確認済み |
| [book/10D-ベクトル・行列・離散構造.md](book/10D-ベクトル・行列・離散構造.md) | book-text、proofs、examples、problems、answers、tables、algorithms、diagrams | 自作 | SRC-MEXT-2018-HIGH-CURRICULUM<br>SRC-MEXT-2018-HIGH-MATH<br>SRC-MEXT-2026-WEB-TERMS |  | Git blob OID確認済み |
| [book/10-数の世界を広げる.md](book/10-数の世界を広げる.md) | book-text、examples、problems、answers、tables | 自作 | SRC-MEXT-2017-JUNIOR-CURRICULUM<br>SRC-MEXT-2017-JUNIOR-MATH<br>SRC-MEXT-2018-HIGH-CURRICULUM<br>SRC-MEXT-2018-HIGH-MATH<br>SRC-MEXT-2026-WEB-TERMS |  | Git blob OID確認済み |
| [book/11-確率とデータ.md](book/11-確率とデータ.md) | book-text、examples、problems、answers、tables | 自作 | SRC-MEXT-2017-JUNIOR-CURRICULUM<br>SRC-MEXT-2017-JUNIOR-MATH<br>SRC-MEXT-2018-HIGH-CURRICULUM<br>SRC-MEXT-2018-HIGH-MATH<br>SRC-MEXT-2026-WEB-TERMS |  | Git blob OID確認済み |
| [book/12-極限と微積分.md](book/12-極限と微積分.md) | book-text、proofs、examples、problems、answers、tables、diagrams | 自作 | SRC-MEXT-2018-HIGH-CURRICULUM<br>SRC-MEXT-2018-HIGH-MATH<br>SRC-MEXT-2026-WEB-TERMS |  | Git blob OID確認済み |
| [book/13-構造と空間.md](book/13-構造と空間.md) | book-text、examples、problems、answers、tables | 自作 |  |  | Git blob OID確認済み |
| [book/14-実数と一変数解析.md](book/14-実数と一変数解析.md) | book-text、proofs、examples、problems、answers、tables | 自作 | SRC-LEBL-2021-BASIC-ANALYSIS-I<br>SRC-HUNTER-2014-INTRO-REAL-ANALYSIS |  | Git blob OID確認済み |
| [book/15-線形写像と線形代数.md](book/15-線形写像と線形代数.md) | book-text、proofs、examples、problems、answers、tables | 自作 | SRC-AXLER-2026-LADR4E<br>SRC-BOYD-VANDENBERGHE-2018-VMLS<br>SRC-MIT-OCW-2019-18-335J |  | Git blob OID確認済み |
| [book/16-群・環・体・加群.md](book/16-群・環・体・加群.md) | book-text、proofs、examples、problems、answers、tables | 自作 | SRC-JUDSON-BEEZER-2025-AATA<br>SRC-SHARIFI-ND-ABSTRACT-ALGEBRA<br>SRC-MILNE-2022-FT510<br>SRC-STACKS-2026-ALGEBRA-FIELDS |  | Git blob OID確認済み |
| [book/17-距離・位相・多様体.md](book/17-距離・位相・多様体.md) | book-text、proofs、examples、problems、answers、tables | 自作 | SRC-LEBL-2021-BASIC-ANALYSIS-I<br>SRC-HATCHER-2005-POINT-SET-TOPOLOGY<br>SRC-MIT-OCW-2004-18-901<br>SRC-MORRIS-2024-TOPOLOGY-WITHOUT-TEARS<br>SRC-LEE-2011-ITM2<br>SRC-HATCHER-2002-ALGEBRAIC-TOPOLOGY |  | Git blob OID確認済み |
| [book/18-多変数・複素・関数解析.md](book/18-多変数・複素・関数解析.md) | book-text、proofs、examples、problems、answers、tables、diagrams | 自作 | SRC-LEBL-2026-BASIC-ANALYSIS-II<br>SRC-MIT-OCW-2010-18-02SC<br>SRC-LEBL-2026-COMPLEX-ANALYSIS<br>SRC-MIT-OCW-2018-18-04<br>SRC-MIT-OCW-2021-18-102<br>SRC-BOTELHO-PELLEGRINO-TEIXEIRA-2025-FA |  | Git blob OID確認済み |
| [book/19-測度・確率・統計推測.md](book/19-測度・確率・統計推測.md) | book-text、proofs、examples、problems、answers、tables、diagrams | 自作 | SRC-AXLER-2020-MIRA<br>SRC-DURRETT-2019-PTE5<br>SRC-MIT-OCW-2016-18-650<br>SRC-WASSERMAN-2004-ALL-STATISTICS<br>SRC-ASA-2016-PVALUES<br>SRC-GELMAN-ETAL-2013-BDA3<br>SRC-HERNAN-ROBINS-2024-WHATIF |  | Git blob OID確認済み |
| [book/20-微分方程式・力学系・数値解析.md](book/20-微分方程式・力学系・数値解析.md) | book-text、proofs、examples、problems、answers、tables、algorithms、diagrams | 自作 | SRC-TESCHL-2012-ODEDS<br>SRC-TESCHL-2026-PDE<br>SRC-LEVEQUE-2007-FDM<br>SRC-HAIRER-LUBICH-WANNER-2006-GNI2 |  | Git blob OID確認済み |
| [book/21-整数論・組合せ論・グラフ理論.md](book/21-整数論・組合せ論・グラフ理論.md) | book-text、proofs、examples、problems、answers、tables、algorithms、diagrams | 自作 | SRC-STEIN-2017-ENT<br>SRC-WILF-1994-GF2<br>SRC-STANLEY-2012-EC1-2E<br>SRC-STANLEY-2023-EC2-2E<br>SRC-DIESTEL-2025-GT6<br>SRC-ERICKSON-2019-ALGORITHMS<br>SRC-ALON-SPENCER-2016-PM4 |  | Git blob OID確認済み |
| [book/22-微分幾何・代数的位相・代数幾何.md](book/22-微分幾何・代数的位相・代数幾何.md) | book-text、proofs、examples、problems、answers、tables、algorithms、diagrams | 自作 | SRC-LEE-2013-SMOOTH2<br>SRC-LEE-2018-RIEMANNIAN2<br>SRC-HATCHER-2002-AT<br>SRC-STACKS-2026<br>SRC-VAKIL-2025-RISING-SEA |  | Git blob OID確認済み |
| [book/23-論理・集合論・圏論・計算理論.md](book/23-論理・集合論・圏論・計算理論.md) | book-text、proofs、examples、problems、answers、tables、algorithms、diagrams、code-fragments | 自作 | SRC-OPENLOGIC-2026-SLC<br>SRC-OPENLOGIC-2026-IC<br>SRC-OPENLOGIC-2026-SET-THEORY<br>SRC-LEINSTER-2014-BCT-V2<br>SRC-MARKER-2024-INVITATION-LOGIC<br>SRC-JECH-2003-SET-THEORY3<br>SRC-LEAN-2026-REFERENCE-4-32-0<br>SRC-CHEN-2023-COMPUTABILITY-COMPLEXITY<br>SRC-CLAY-2026-P-VS-NP |  | Git blob OID確認済み |
| [book/24-有限群と表現論.md](book/24-有限群と表現論.md) | book-text、proofs、examples、problems、answers、tables、algorithms、diagrams、code-fragments | 自作 | SRC-JUDSON-BEEZER-2025-AATA<br>SRC-MILNE-2025-GT401<br>SRC-ROTMAN-1995-GROUPS4<br>SRC-ETINGOF-ETAL-2011-IRT<br>SRC-WEBB-2016-FGRT<br>SRC-SERRE-1977-LRFG<br>SRC-ISAACS-1976-CTFG-CORR<br>SRC-GLS-1994-CFSG1<br>SRC-GAP-REF-4.16.0 |  | Git blob OID確認済み |
| [book/25-可換代数とホモロジー代数.md](book/25-可換代数とホモロジー代数.md) | book-text、proofs、examples、problems、answers、tables、algorithms、diagrams、code-fragments | 自作 | SRC-ATIYAH-MACDONALD-1969-ICA<br>SRC-MATSUMURA-1987-CRT<br>SRC-EISENBUD-1995-CAAG-CORR<br>SRC-WEIBEL-1994-IHA-CORR<br>SRC-ROTMAN-2009-IHA2<br>SRC-STACKS-ED88FF78-2026 |  | Git blob OID確認済み |
| [book/26-体とGalois理論.md](book/26-体とGalois理論.md) | book-text、proofs、examples、problems、answers、tables、algorithms、diagrams、code-fragments | 自作 | SRC-JUDSON-BEEZER-2025-AATA<br>SRC-MILNE-2022-FT510<br>SRC-STACKS-ED88FF78-2026-FIELDS-UNI013 |  | Git blob OID確認済み |
| [book/27-結合・非結合・普遍代数.md](book/27-結合・非結合・普遍代数.md) | book-text、proofs、examples、problems、answers、tables、algorithms、diagrams、code-fragments | 自作 | SRC-MIT-OCW-2023-18-706<br>SRC-LAM-2001-FCNR2<br>SRC-MIT-OCW-2020-18-745<br>SRC-MCCRIMMON-2004-TJA<br>SRC-BURRIS-SANKAPPANAVAR-2012-CUA<br>SRC-BIRKHOFF-1935-ABSTRACT-ALGEBRAS |  | Git blob OID確認済み |
| [book/28-一般位相・ネット・距離化.md](book/28-一般位相・ネット・距離化.md) | book-text、proofs、examples、problems、answers、tables、algorithms、diagrams、code-fragments | 自作 | SRC-MUNKRES-1999-TOPOLOGY2<br>SRC-KELLEY-2017-GT<br>SRC-BOURBAKI-1995-GT1-4<br>SRC-HERRLICH-2006-AC<br>SRC-MORRIS-2024-TOPOLOGY-WITHOUT-TEARS<br>SRC-MIT-OCW-2004-18-901 |  | Git blob OID確認済み |
| [book/29-代数的位相・被覆・ホモロジー.md](book/29-代数的位相・被覆・ホモロジー.md) | book-text、proofs、examples、problems、answers、tables、algorithms、diagrams、code-fragments | 自作 | SRC-LEE-2011-ITM2<br>SRC-HATCHER-2002-AT<br>SRC-MIT-OCW-2016-18-905<br>SRC-MIT-OCW-2020-18-906<br>SRC-MAY-1999-CCAT<br>SRC-MUNKRES-KRANTZ-PARKS-2025-EAT2 |  | Git blob OID確認済み |
| [book/30-滑らかな多様体・微分位相.md](book/30-滑らかな多様体・微分位相.md) | book-text、proofs、examples、problems、answers、tables、algorithms、diagrams、code-fragments | 自作 | SRC-LEE-2013-SMOOTH2<br>SRC-GUILLEMIN-POLLACK-1974-DT<br>SRC-BOTT-TU-1982-DFAT<br>SRC-GUILLEMIN-HAINE-2018-DIFFERENTIAL-FORMS |  | Git blob OID確認済み |
| [book/31-Riemann・シンプレクティック幾何と束.md](book/31-Riemann・シンプレクティック幾何と束.md) | book-text、proofs、examples、problems、answers、tables、algorithms、diagrams、code-fragments | 自作 | SRC-LEE-2018-RIEMANNIAN2<br>SRC-MIT-OCW-2020-18-745<br>SRC-LEE-2013-SMOOTH2<br>SRC-BOTT-TU-1982-DFAT<br>SRC-TU-2017-DIFFERENTIAL-GEOMETRY<br>SRC-CANNAS-DA-SILVA-2008-SYMPLECTIC<br>SRC-HUSEMOLLER-1994-FIBRE-BUNDLES3 |  | Git blob OID確認済み |
| [book/32-関数解析・作用素論.md](book/32-関数解析・作用素論.md) | book-text、proofs、examples、problems、answers、tables、algorithms、diagrams、code-fragments | 自作 | SRC-MIT-OCW-2021-18-102<br>SRC-BREZIS-2011-FA-SOBOLEV-PDE<br>SRC-CONWAY-1990-FA2<br>SRC-DYATLOV-2022-18-155<br>SRC-SCHMUDGEN-2012-UNBOUNDED<br>SRC-STRUNG-2021-CSTAR<br>SRC-ALAOGLU-1940-WEAK-TOPOLOGIES<br>SRC-GELFAND-NEUMARK-1943-CSTAR |  | Git blob OID確認済み |
| [book/33-複素解析・写像論・多変数.md](book/33-複素解析・写像論・多変数.md) | book-text、proofs、examples、problems、answers、tables、algorithms、diagrams、code-fragments | 自作 | SRC-LEBL-2026-COMPLEX-ANALYSIS<br>SRC-CONWAY-1978-FOCV1-2E<br>SRC-FORSTER-1981-RIEMANN-SURFACES<br>SRC-RANSFORD-1995-POTENTIAL<br>SRC-CHANDRASEKHARAN-1985-ELLIPTIC<br>SRC-BEALS-WONG-2010-SPECIAL-FUNCTIONS<br>SRC-LEBL-2026-SCV<br>SRC-MONTEL-1907-SUITES-FONCTIONS<br>SRC-HARTOGS-1906-SEVERAL-VARIABLES<br>SRC-NIST-DLMF |  | Git blob OID確認済み |
| [book/34-近似理論・数値計算.md](book/34-近似理論・数値計算.md) | book-text、proofs、examples、problems、answers、tables、algorithms、diagrams | 自作 | SRC-OVALL-2024-NM<br>SRC-TREFETHEN-2019-ATAP-EXT<br>SRC-NIST-DLMF<br>SRC-SAAD-2003-IMSL2<br>SRC-BRENNER-SCOTT-2008-MTFEM3<br>SRC-LEVEQUE-2002-FVMHP<br>SRC-VERFURTH-2013-APEET-FEM |  | Git blob OID確認済み |
| [book/35-代数的・解析的整数論.md](book/35-代数的・解析的整数論.md) | book-text、proofs、examples、problems、answers、tables、algorithms、diagrams、code-fragments | 自作 | SRC-MILNE-2020-ANT308<br>SRC-MIT-OCW-2021-18785-NT1<br>SRC-APOSTOL-1976-IANT<br>SRC-MONTGOMERY-VAUGHAN-2006-MNT1<br>SRC-COHEN-2007-NT1<br>SRC-NIST-DLMF |  | Git blob OID確認済み |
| [book/36-マトロイド・発展的組合せ論・グラフ算法.md](book/36-マトロイド・発展的組合せ論・グラフ算法.md) | book-text、proofs、examples、problems、answers、tables、algorithms、diagrams、code-fragments | 自作 | SRC-OXLEY-2011-MATROID2<br>SRC-SCHRIJVER-2003-CO<br>SRC-FUJISHIGE-2005-SFO2<br>SRC-CYGAN-ETAL-2015-PA<br>SRC-WILLIAMSON-SHMOYS-2011-DAA<br>SRC-STANLEY-2012-EC1-2E<br>SRC-STANLEY-2023-EC2-2E<br>SRC-FLAJOLET-SEDGEWICK-2009-AC<br>SRC-DIESTEL-2025-GT6<br>SRC-ALON-SPENCER-2016-PM4<br>SRC-AHK-2018-HODGE-CG<br>SRC-CCPV-2011-SUBMOD-MATROID |  | Git blob OID確認済み |
| [book/37-最適化・情報・数理モデル.md](book/37-最適化・情報・数理モデル.md) | book-text、proofs、examples、problems、answers、tables、algorithms、diagrams、code-fragments | 自作 | SRC-BOYD-VANDENBERGHE-2004-CONVEX<br>SRC-SCHRIJVER-2003-CO<br>SRC-ASTROM-MURRAY-2008-FEEDBACK<br>SRC-MIT-OCW-2008-16-323-OPTIMAL-CONTROL<br>SRC-SHANNON-1948-COMMUNICATION<br>SRC-COVER-THOMAS-2006-EIT2<br>SRC-RSA-1978-PUBLIC-KEY<br>SRC-BONEH-SHOUP-2023-APPLIED-CRYPTO-06<br>SRC-NIST-2024-PQC-STANDARDS<br>SRC-MIT-OCW-2015-18-354J-CONTINUUM<br>SRC-MIT-OCW-2005-6-013-EM<br>SRC-MIT-OCW-2016-8-04-QUANTUM<br>SRC-MIT-OCW-2013-8-333-STATMECH<br>SRC-MIT-OCW-2020-8-962-GR<br>SRC-MIT-OCW-2010-18-03-SIR<br>SRC-MURRAY-2002-MATH-BIO-I3<br>SRC-OSBORNE-2004-IGT<br>SRC-OSBORNE-RUBINSTEIN-2023-MICRO2<br>SRC-ARROW-DEBREU-1954-COMPETITIVE-EQUILIBRIUM |  | Git blob OID確認済み |
| [book/90-大学数学への地図.md](book/90-大学数学への地図.md) | book-text、examples、problems、answers、tables | 自作 |  |  | Git blob OID確認済み |
| [book/91-現代数学の分野地図.md](book/91-現代数学の分野地図.md) | book-text、tables、problems、answers、bibliographic-guidance | 自作 | SRC-MSC-2020 | USE-MSC-BOOK-91 | Git blob OID確認済み |
| [book/92-研究最前線の読み方.md](book/92-研究最前線の読み方.md) | book-text、tables、problems、answers、bibliographic-guidance | 自作 | SRC-MSC-2020<br>SRC-ZBMATH-OPEN<br>SRC-MATHSCINET<br>SRC-ARXIV-MATH<br>SRC-CROSSREF<br>SRC-DOI-RESOLVER<br>SRC-IMU-ICM-PROCEEDINGS<br>SRC-GGMT-2024-MARTON-ARXIV-V2<br>SRC-GGMT-2026-MARTON-BOUNDED-TORSION<br>SRC-NAIR-2026-ADDITIVE-INFORMATION-SURVEY<br>SRC-RAGHAVAN-2026-FREIMAN-RUZSA-V2<br>SRC-MATHSCINET-MR5020798<br>SRC-CAMBRIDGE-2026-MARTON-REPOSITORY<br>SRC-GUTH-MAYNARD-2026-DIRICHLET-LARGE-VALUES<br>SRC-GUTH-MAYNARD-2026-ARXIV-V2<br>SRC-STARICHKOVA-2025-SHORT-INTERVALS<br>SRC-CHEN-GUPTA-LI-2026-CHARACTER-LARGE-VALUES-V2<br>SRC-MARDI-2026-GUTH-MAYNARD |  | Git blob OID確認済み |
| [book/assets/11-truncated-axis.svg](book/assets/11-truncated-axis.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/app001-cross-domain-state-flow.svg](book/assets/app001-cross-domain-state-flow.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/app001-model-audit.svg](book/assets/app001-model-audit.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/app001-optimization-guarantees.svg](book/assets/app001-optimization-guarantees.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/elem11-inverse-proportion.svg](book/assets/elem11-inverse-proportion.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/elem11-temperature-line.svg](book/assets/elem11-temperature-line.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/high002-complex-plane.svg](book/assets/high002-complex-plane.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/high003-exp-log.svg](book/assets/high003-exp-log.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/high003-unit-circle.svg](book/assets/high003-unit-circle.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/high004-ftc-accumulation.svg](book/assets/high004-ftc-accumulation.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/high004-secant-tangent.svg](book/assets/high004-secant-tangent.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/high005-conics-coordinates.svg](book/assets/high005-conics-coordinates.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/high005-graph-matrix.svg](book/assets/high005-graph-matrix.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/high005-vector-affine.svg](book/assets/high005-vector-affine.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/high006-quadratic-discriminant.svg](book/assets/high006-quadratic-discriminant.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/high007-directed-ceva.svg](book/assets/high007-directed-ceva.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/high007-power-circles.svg](book/assets/high007-power-circles.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/sec002-function-families.svg](book/assets/sec002-function-families.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/sec003-perpendicular-bisector.svg](book/assets/sec003-perpendicular-bisector.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/sec003-pythagorean-dissection.svg](book/assets/sec003-pythagorean-dissection.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/sec004-distribution-tools.svg](book/assets/sec004-distribution-tools.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni001-completeness-intervals.svg](book/assets/uni001-completeness-intervals.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni001-darboux-sums.svg](book/assets/uni001-darboux-sums.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni001-pointwise-uniform.svg](book/assets/uni001-pointwise-uniform.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni002-basis-coordinates.svg](book/assets/uni002-basis-coordinates.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni002-kernel-image.svg](book/assets/uni002-kernel-image.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni002-projection-least-squares.svg](book/assets/uni002-projection-least-squares.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni003-field-extension.svg](book/assets/uni003-field-extension.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni003-group-action.svg](book/assets/uni003-group-action.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni003-structure-homomorphism.svg](book/assets/uni003-structure-homomorphism.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni004-manifold-charts.svg](book/assets/uni004-manifold-charts.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni004-metric-topology.svg](book/assets/uni004-metric-topology.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni004-quotient-gluing.svg](book/assets/uni004-quotient-gluing.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni005-complex-rigidity.svg](book/assets/uni005-complex-rigidity.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni005-finite-infinite.svg](book/assets/uni005-finite-infinite.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni005-linearization.svg](book/assets/uni005-linearization.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni006-convergence.svg](book/assets/uni006-convergence.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni006-inference.svg](book/assets/uni006-inference.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni006-measure-integration.svg](book/assets/uni006-measure-integration.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni007-discretization-errors.svg](book/assets/uni007-discretization-errors.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni007-phase-stability.svg](book/assets/uni007-phase-stability.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni007-well-posedness.svg](book/assets/uni007-well-posedness.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni008-congruence-crt.svg](book/assets/uni008-congruence-crt.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni008-generating-double-counting.svg](book/assets/uni008-generating-double-counting.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni008-graph-invariants-algorithms.svg](book/assets/uni008-graph-invariants-algorithms.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni009-affine-localization.svg](book/assets/uni009-affine-localization.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni009-chain-homology.svg](book/assets/uni009-chain-homology.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni009-smooth-local-global.svg](book/assets/uni009-smooth-local-global.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni010-four-layers.svg](book/assets/uni010-four-layers.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni011-character-decomposition.svg](book/assets/uni011-character-decomposition.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni011-linearization.svg](book/assets/uni011-linearization.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni012-derived-defect.svg](book/assets/uni012-derived-defect.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni012-local-global.svg](book/assets/uni012-local-global.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni013-galois-correspondence.svg](book/assets/uni013-galois-correspondence.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni013-separability-normality.svg](book/assets/uni013-separability-normality.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni014-algebra-axioms.svg](book/assets/uni014-algebra-axioms.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni014-artin-wedderburn.svg](book/assets/uni014-artin-wedderburn.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni014-universal-hsp.svg](book/assets/uni014-universal-hsp.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni015-metrization-compactification.svg](book/assets/uni015-metrization-compactification.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni015-net-filter-convergence.svg](book/assets/uni015-net-filter-convergence.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni015-product-tychonoff.svg](book/assets/uni015-product-tychonoff.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni016-cellular-homology.svg](book/assets/uni016-cellular-homology.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni016-covering-lifting.svg](book/assets/uni016-covering-lifting.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni016-invariants-limits.svg](book/assets/uni016-invariants-limits.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni017-atlas-tangent.svg](book/assets/uni017-atlas-tangent.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni017-forms-stokes-derham.svg](book/assets/uni017-forms-stokes-derham.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni017-regular-value-transversality.svg](book/assets/uni017-regular-value-transversality.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni018-connection-curvature.svg](book/assets/uni018-connection-curvature.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni018-structure-layers.svg](book/assets/uni018-structure-layers.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni018-symplectic-hamiltonian.svg](book/assets/uni018-symplectic-hamiltonian.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni019-distribution-sobolev-weak-solution.svg](book/assets/uni019-distribution-sobolev-weak-solution.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni019-operator-spectrum-fredholm.svg](book/assets/uni019-operator-spectrum-fredholm.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni019-weak-topology-duality.svg](book/assets/uni019-weak-topology-duality.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni020-analytic-continuation.svg](book/assets/uni020-analytic-continuation.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni020-conformal-potential.svg](book/assets/uni020-conformal-potential.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni020-one-several-variables.svg](book/assets/uni020-one-several-variables.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni021-error-budget.svg](book/assets/uni021-error-budget.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni021-fem-fvm-adaptivity.svg](book/assets/uni021-fem-fvm-adaptivity.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni021-interpolation-nodes.svg](book/assets/uni021-interpolation-nodes.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni022-euler-product.svg](book/assets/uni022-euler-product.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni022-local-global.svg](book/assets/uni022-local-global.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni022-number-field-lattice.svg](book/assets/uni022-number-field-lattice.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni023-graph-decomposition.svg](book/assets/uni023-graph-decomposition.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni023-matroid-independence.svg](book/assets/uni023-matroid-independence.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/assets/uni023-submodular-optimization.svg](book/assets/uni023-submodular-optimization.svg) | svg-diagrams | 自作 |  |  | Git blob OID確認済み |
| [book/SUMMARY.md](book/SUMMARY.md) | navigation、dependency-map、mermaid-diagram | 自作 |  |  | Git blob OID確認済み |
| [book/概念の地図.md](book/概念の地図.md) | navigation、dependency-map、mermaid-diagram | 自作 |  |  | Git blob OID確認済み |
| [book/記号と用語.md](book/記号と用語.md) | generated-reference、machine-readable-metadata、validation-code | 自作 | SRC-BIPM-2026-SI-9-401<br>SRC-GITHUB-2026-MATH-MARKDOWN |  | Git blob OID確認済み |
| [CONTRIBUTING.md](CONTRIBUTING.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [COVERAGE.md](COVERAGE.md) | generated-ledger、machine-readable-metadata、validation-code | 自作 | SRC-MSC-2020<br>SRC-MEXT-2017-ELEMENTARY-MATH<br>SRC-MEXT-2017-JUNIOR-MATH<br>SRC-MEXT-2018-HIGH-MATH<br>SRC-MEXT-2026-WEB-TERMS | USE-MSC-COVERAGE-MD<br>USE-MEXT-COVERAGE-MD | Git blob OID確認済み |
| [examples/app001-applied-models.ps1](examples/app001-applied-models.ps1) | examples、algorithms、verification-code | 自作 |  |  | Git blob OID確認済み |
| [examples/uni006-bernoulli.ps1](examples/uni006-bernoulli.ps1) | examples、algorithms | 自作 |  |  | Git blob OID確認済み |
| [examples/uni007-ode-methods.ps1](examples/uni007-ode-methods.ps1) | examples、algorithms | 自作 |  |  | Git blob OID確認済み |
| [examples/uni008-discrete-structures.ps1](examples/uni008-discrete-structures.ps1) | examples、algorithms | 自作 |  |  | Git blob OID確認済み |
| [examples/uni009-geometry-topology.ps1](examples/uni009-geometry-topology.ps1) | examples、algorithms | 自作 |  |  | Git blob OID確認済み |
| [examples/uni010-foundations.ps1](examples/uni010-foundations.ps1) | examples、algorithms、proof-checkers | 自作 |  |  | Git blob OID確認済み |
| [examples/uni011-finite-groups.ps1](examples/uni011-finite-groups.ps1) | examples、algorithms、verification-code | 自作 |  |  | Git blob OID確認済み |
| [examples/uni012-commutative-homological.ps1](examples/uni012-commutative-homological.ps1) | examples、algorithms、verification-code | 自作 |  |  | Git blob OID確認済み |
| [examples/uni013-field-galois.ps1](examples/uni013-field-galois.ps1) | examples、algorithms、verification-code | 自作 |  |  | Git blob OID確認済み |
| [examples/uni014-algebra-systems.ps1](examples/uni014-algebra-systems.ps1) | examples、algorithms、verification-code | 自作 |  |  | Git blob OID確認済み |
| [examples/uni015-general-topology.ps1](examples/uni015-general-topology.ps1) | examples、algorithms、verification-code | 自作 |  |  | Git blob OID確認済み |
| [examples/uni016-algebraic-topology.ps1](examples/uni016-algebraic-topology.ps1) | examples、algorithms、verification-code | 自作 |  |  | Git blob OID確認済み |
| [examples/uni017-differential-topology.ps1](examples/uni017-differential-topology.ps1) | examples、algorithms、verification-code | 自作 |  |  | Git blob OID確認済み |
| [examples/uni018-geometric-structures.ps1](examples/uni018-geometric-structures.ps1) | examples、algorithms、verification-code | 自作 |  |  | Git blob OID確認済み |
| [examples/uni019-functional-operator-analysis.ps1](examples/uni019-functional-operator-analysis.ps1) | examples、algorithms、verification-code | 自作 |  |  | Git blob OID確認済み |
| [examples/uni020-complex-mapping-several-variables.ps1](examples/uni020-complex-mapping-several-variables.ps1) | examples、algorithms、verification-code | 自作 |  |  | Git blob OID確認済み |
| [examples/uni021-approximation-numerics.ps1](examples/uni021-approximation-numerics.ps1) | examples、algorithms、verification-code | 自作 |  |  | Git blob OID確認済み |
| [examples/uni022-number-theory.ps1](examples/uni022-number-theory.ps1) | examples、algorithms、verification-code | 自作 |  |  | Git blob OID確認済み |
| [examples/uni023-matroid-combinatorics.ps1](examples/uni023-matroid-combinatorics.ps1) | examples、algorithms、verification-code | 自作 |  |  | Git blob OID確認済み |
| [LICENSE.md](LICENSE.md) | policy、template、project-metadata | 自作 |  | USE-OSI-MIT-LICENSE | Git blob OID確認済み |
| [metadata/coverage.json](metadata/coverage.json) | generated-ledger、machine-readable-metadata、validation-code | 自作 | SRC-MSC-2020<br>SRC-MEXT-2017-ELEMENTARY-MATH<br>SRC-MEXT-2017-JUNIOR-MATH<br>SRC-MEXT-2018-HIGH-MATH<br>SRC-MEXT-2026-WEB-TERMS | USE-MSC-COVERAGE-JSON<br>USE-MEXT-COVERAGE-JSON | Git blob OID確認済み |
| [metadata/dependencies.json](metadata/dependencies.json) | machine-readable-metadata、validation-code | 自作 |  |  | Git blob OID確認済み |
| [metadata/notation.json](metadata/notation.json) | generated-reference、machine-readable-metadata、validation-code | 自作 | SRC-BIPM-2026-SI-9-401<br>SRC-GITHUB-2026-MATH-MARKDOWN |  | Git blob OID確認済み |
| [metadata/research-cards.json](metadata/research-cards.json) | generated-ledger、machine-readable-metadata、validation-code | 自作 | SRC-GGMT-2024-MARTON-ARXIV-V2<br>SRC-GGMT-2026-MARTON-BOUNDED-TORSION<br>SRC-NAIR-2026-ADDITIVE-INFORMATION-SURVEY<br>SRC-RAGHAVAN-2026-FREIMAN-RUZSA-V2<br>SRC-MATHSCINET-MR5020798<br>SRC-CAMBRIDGE-2026-MARTON-REPOSITORY<br>SRC-GUTH-MAYNARD-2026-DIRICHLET-LARGE-VALUES<br>SRC-GUTH-MAYNARD-2026-ARXIV-V2<br>SRC-STARICHKOVA-2025-SHORT-INTERVALS<br>SRC-CHEN-GUPTA-LI-2026-CHARACTER-LARGE-VALUES-V2<br>SRC-MARDI-2026-GUTH-MAYNARD |  | Git blob OID確認済み |
| [metadata/rights.json](metadata/rights.json) | generated-ledger、machine-readable-metadata、validation-code | 自作 | SRC-MSC-2020<br>SRC-MEXT-2026-WEB-TERMS |  | self-registry |
| [metadata/task-selection.json](metadata/task-selection.json) | generated-ledger、machine-readable-metadata、validation-code | 自作 |  |  | Git blob OID確認済み |
| [ops/DAILY_TASK.md](ops/DAILY_TASK.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [ops/runs/2026-07-13-ELEM-010.md](ops/runs/2026-07-13-ELEM-010.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [ops/runs/2026-07-13-ELEM-011.md](ops/runs/2026-07-13-ELEM-011.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [ops/runs/2026-07-13-SOURCE-001.md](ops/runs/2026-07-13-SOURCE-001.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [ops/runs/2026-07-14-SEC-001.md](ops/runs/2026-07-14-SEC-001.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [ops/runs/2026-07-14-SEC-002.md](ops/runs/2026-07-14-SEC-002.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [ops/runs/2026-07-14-SEC-003.md](ops/runs/2026-07-14-SEC-003.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [ops/runs/2026-07-14-SEC-005.md](ops/runs/2026-07-14-SEC-005.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [ops/runs/2026-07-15-HIGH-001.md](ops/runs/2026-07-15-HIGH-001.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [ops/runs/2026-07-15-HIGH-002.md](ops/runs/2026-07-15-HIGH-002.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [ops/runs/2026-07-15-HIGH-003.md](ops/runs/2026-07-15-HIGH-003.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [ops/runs/2026-07-15-HIGH-006.md](ops/runs/2026-07-15-HIGH-006.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [ops/runs/2026-07-15-SEC-004.md](ops/runs/2026-07-15-SEC-004.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [ops/runs/2026-07-16-HIGH-004.md](ops/runs/2026-07-16-HIGH-004.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [ops/runs/2026-07-16-HIGH-005.md](ops/runs/2026-07-16-HIGH-005.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [ops/runs/2026-07-16-HIGH-007.md](ops/runs/2026-07-16-HIGH-007.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [ops/runs/2026-07-16-UNI-001.md](ops/runs/2026-07-16-UNI-001.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [ops/runs/2026-07-17-UNI-002.md](ops/runs/2026-07-17-UNI-002.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [ops/runs/2026-07-18-UNI-003.md](ops/runs/2026-07-18-UNI-003.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [ops/runs/2026-07-18-UNI-004.md](ops/runs/2026-07-18-UNI-004.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [ops/runs/2026-07-18-UNI-005.md](ops/runs/2026-07-18-UNI-005.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [ops/runs/2026-07-18-UNI-006.md](ops/runs/2026-07-18-UNI-006.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [ops/runs/2026-07-18-UNI-007.md](ops/runs/2026-07-18-UNI-007.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [ops/runs/2026-07-18-UNI-008.md](ops/runs/2026-07-18-UNI-008.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [ops/runs/2026-07-18-UNI-009.md](ops/runs/2026-07-18-UNI-009.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [ops/runs/2026-07-18-UNI-010.md](ops/runs/2026-07-18-UNI-010.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [ops/runs/2026-07-18-UNI-011.md](ops/runs/2026-07-18-UNI-011.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [ops/runs/2026-07-18-UNI-012.md](ops/runs/2026-07-18-UNI-012.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [ops/runs/2026-07-18-UNI-013.md](ops/runs/2026-07-18-UNI-013.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [ops/runs/2026-07-18-UNI-014.md](ops/runs/2026-07-18-UNI-014.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [ops/runs/2026-07-18-UNI-015.md](ops/runs/2026-07-18-UNI-015.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [ops/runs/2026-07-19-UNI-016.md](ops/runs/2026-07-19-UNI-016.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [ops/runs/2026-07-19-UNI-017.md](ops/runs/2026-07-19-UNI-017.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [ops/runs/2026-07-19-UNI-018.md](ops/runs/2026-07-19-UNI-018.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [ops/runs/2026-07-25-UNI-019.md](ops/runs/2026-07-25-UNI-019.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [ops/runs/2026-08-13-META-003.md](ops/runs/2026-08-13-META-003.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [ops/runs/2026-08-13-UNI-020.md](ops/runs/2026-08-13-UNI-020.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [ops/runs/2026-08-14-RES-001.md](ops/runs/2026-08-14-RES-001.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [ops/runs/2026-08-14-UNI-021.md](ops/runs/2026-08-14-UNI-021.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [ops/runs/2026-08-14-UNI-022.md](ops/runs/2026-08-14-UNI-022.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [ops/runs/2026-08-14-UNI-023.md](ops/runs/2026-08-14-UNI-023.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [ops/runs/2026-08-30-APP-001.md](ops/runs/2026-08-30-APP-001.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [ops/runs/2026-08-30-RES-010.md](ops/runs/2026-08-30-RES-010.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [README.md](README.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [RESEARCH_CARDS.md](RESEARCH_CARDS.md) | generated-ledger、machine-readable-metadata、validation-code | 自作 | SRC-GGMT-2024-MARTON-ARXIV-V2<br>SRC-GGMT-2026-MARTON-BOUNDED-TORSION<br>SRC-NAIR-2026-ADDITIVE-INFORMATION-SURVEY<br>SRC-RAGHAVAN-2026-FREIMAN-RUZSA-V2<br>SRC-MATHSCINET-MR5020798<br>SRC-CAMBRIDGE-2026-MARTON-REPOSITORY<br>SRC-GUTH-MAYNARD-2026-DIRICHLET-LARGE-VALUES<br>SRC-GUTH-MAYNARD-2026-ARXIV-V2<br>SRC-STARICHKOVA-2025-SHORT-INTERVALS<br>SRC-CHEN-GUPTA-LI-2026-CHARACTER-LARGE-VALUES-V2<br>SRC-MARDI-2026-GUTH-MAYNARD |  | Git blob OID確認済み |
| [RIGHTS.md](RIGHTS.md) | generated-ledger、machine-readable-metadata、validation-code | 自作 | SRC-MSC-2020<br>SRC-MEXT-2026-WEB-TERMS |  | generated-ledger |
| [ROADMAP.md](ROADMAP.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [scripts/validate.ps1](scripts/validate.ps1) | validation-code | 自作 |  |  | Git blob OID確認済み |
| [scripts/validate_coverage.ps1](scripts/validate_coverage.ps1) | generated-ledger、machine-readable-metadata、validation-code | 自作 | SRC-MSC-2020<br>SRC-MEXT-2017-ELEMENTARY-MATH<br>SRC-MEXT-2017-JUNIOR-MATH<br>SRC-MEXT-2018-HIGH-MATH<br>SRC-MEXT-2026-WEB-TERMS | USE-MSC-COVERAGE-VALIDATOR<br>USE-MEXT-COVERAGE-VALIDATOR | Git blob OID確認済み |
| [scripts/validate_dependencies.ps1](scripts/validate_dependencies.ps1) | machine-readable-metadata、validation-code | 自作 |  |  | Git blob OID確認済み |
| [scripts/validate_notation.ps1](scripts/validate_notation.ps1) | generated-reference、machine-readable-metadata、validation-code | 自作 | SRC-BIPM-2026-SI-9-401<br>SRC-GITHUB-2026-MATH-MARKDOWN |  | Git blob OID確認済み |
| [scripts/validate_research_cards.ps1](scripts/validate_research_cards.ps1) | generated-ledger、machine-readable-metadata、validation-code | 自作 | SRC-GGMT-2024-MARTON-ARXIV-V2<br>SRC-GGMT-2026-MARTON-BOUNDED-TORSION<br>SRC-NAIR-2026-ADDITIVE-INFORMATION-SURVEY<br>SRC-RAGHAVAN-2026-FREIMAN-RUZSA-V2<br>SRC-MATHSCINET-MR5020798<br>SRC-CAMBRIDGE-2026-MARTON-REPOSITORY<br>SRC-GUTH-MAYNARD-2026-DIRICHLET-LARGE-VALUES<br>SRC-GUTH-MAYNARD-2026-ARXIV-V2<br>SRC-STARICHKOVA-2025-SHORT-INTERVALS<br>SRC-CHEN-GUPTA-LI-2026-CHARACTER-LARGE-VALUES-V2<br>SRC-MARDI-2026-GUTH-MAYNARD |  | Git blob OID確認済み |
| [scripts/validate_rights.ps1](scripts/validate_rights.ps1) | generated-ledger、machine-readable-metadata、validation-code | 自作 | SRC-MSC-2020<br>SRC-MEXT-2026-WEB-TERMS |  | Git blob OID確認済み |
| [scripts/validate_task_selection.ps1](scripts/validate_task_selection.ps1) | generated-ledger、machine-readable-metadata、validation-code | 自作 |  |  | Git blob OID確認済み |
| [SOURCES.md](SOURCES.md) | policy、template、project-metadata | 自作 |  |  | Git blob OID確認済み |
| [TASK_SELECTION.md](TASK_SELECTION.md) | generated-ledger、machine-readable-metadata、validation-code | 自作 |  |  | Git blob OID確認済み |

## 第三者素材の許諾・引用区画

| 利用ID | ファイル | 範囲 | 権利状態 | 出典ID | 根拠 | 改変・引用目的 | 必要な対応 |
|---|---|---|---|---|---|---|---|
| USE-MEXT-COVERAGE-JSON | [metadata/coverage.json](metadata/coverage.json) | educationCoverageの領域名と教育段階の構成 | 利用許諾済み | SRC-MEXT-2017-ELEMENTARY-MATH<br>SRC-MEXT-2017-JUNIOR-MATH<br>SRC-MEXT-2018-HIGH-MATH<br>SRC-MEXT-2026-WEB-TERMS | [GOV-JP-TERMS-2.0-CC-BY-4.0-COMPATIBLE](https://www.mext.go.jp/b_menu/1351168.htm) | 教育内容を30領域へ整理し、英語ID、成熟度、章、バックログ、残作業を付加した。 | 出典・加工表示を保ち、第三者権利が含まれないことを更新時に確認する。 |
| USE-MEXT-COVERAGE-MD | [COVERAGE.md](COVERAGE.md) | 生成ブロック中の初等・中等教育領域表 | 利用許諾済み | SRC-MEXT-2017-ELEMENTARY-MATH<br>SRC-MEXT-2017-JUNIOR-MATH<br>SRC-MEXT-2018-HIGH-MATH<br>SRC-MEXT-2026-WEB-TERMS | [GOV-JP-TERMS-2.0-CC-BY-4.0-COMPATIBLE](https://www.mext.go.jp/b_menu/1351168.htm) | 正本JSONから成熟度、章対応、残作業を含む独自の表へ生成した。 | 出典・加工表示を保つ。 |
| USE-MEXT-COVERAGE-VALIDATOR | [scripts/validate_coverage.ps1](scripts/validate_coverage.ps1) | expectedEducationの教育段階・領域名と整合条件 | 利用許諾済み | SRC-MEXT-2017-ELEMENTARY-MATH<br>SRC-MEXT-2017-JUNIOR-MATH<br>SRC-MEXT-2018-HIGH-MATH<br>SRC-MEXT-2026-WEB-TERMS | [GOV-JP-TERMS-2.0-CC-BY-4.0-COMPATIBLE](https://www.mext.go.jp/b_menu/1351168.htm) | 教育領域を検証用の定数列と整合条件へ変換した。 | 出典・加工表示を保つ。 |
| USE-MSC-BOOK-91 | [book/91-現代数学の分野地図.md](book/91-現代数学の分野地図.md) | 「MSC2020による網羅性の点検」節の2桁コード、領域要約、分類の配列 | 利用許諾済み | SRC-MSC-2020 | [CC-BY-NC-SA-4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/) | 2桁分類を本書用にグループ化し、日本語で要約して章の置き場所を追加した。 | この区画へCC BY-NC-SA 4.0を適用し、独自部分のMIT Licenseから切り分ける。 |
| USE-MSC-COVERAGE-JSON | [metadata/coverage.json](metadata/coverage.json) | mscCoverageの2桁コード、分類名の日本語要約、配列 | 利用許諾済み | SRC-MSC-2020 | [CC-BY-NC-SA-4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/) | 2桁分類名を日本語で要約し、本書の成熟度・章・バックログ情報を付加した。 | MSC由来フィールドを同ライセンスの区画として維持する。 |
| USE-MSC-COVERAGE-MD | [COVERAGE.md](COVERAGE.md) | 生成ブロック中のMSC2020大分類表 | 利用許諾済み | SRC-MSC-2020 | [CC-BY-NC-SA-4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/) | 正本JSONから日本語要約、成熟度、章対応、残作業を含む表へ生成した。 | MSC由来表を同ライセンスの区画として維持する。 |
| USE-MSC-COVERAGE-VALIDATOR | [scripts/validate_coverage.ps1](scripts/validate_coverage.ps1) | expectedMscCodesとMSC件数・同一性の検証データ | 利用許諾済み | SRC-MSC-2020 | [CC-BY-NC-SA-4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/) | 2桁コードを検証用の定数列と整合条件へ変換した。 | MSC由来検証データを同ライセンスの区画として維持する。 |
| USE-OSI-MIT-LICENSE | [LICENSE.md](LICENSE.md) | 冒頭のMIT License標準本文から免責条項まで | 利用許諾済み | SRC-OSI-MIT-LICENSE | [MIT](https://opensource.org/license/mit) | 標準本文は言い換えず、年と権利者欄をCopyright 2026 mathematics contributorsとして補った。GitHubのライセンス検出を妨げないようLICENSE.mdは標準本文だけに保ち、第三者素材の個別条件はREADME.mdとRIGHTS.mdに分離した。 | 著作権表示またはライセンス方針を変更するときは、所有者の明示的決定と標準本文との再照合を行う。 |

帰属表示と適用範囲:

- USE-MEXT-COVERAGE-JSON: 文部科学省の学習指導要領および解説。出典・加工表示、非推奨表示、第三者権利の別途確認を条件とする再利用。
- USE-MEXT-COVERAGE-MD: 文部科学省の学習指導要領および解説。出典・加工表示、非推奨表示、第三者権利の別途確認を条件とする再利用。
- USE-MEXT-COVERAGE-VALIDATOR: 文部科学省の学習指導要領および解説。出典・加工表示、非推奨表示、第三者権利の別途確認を条件とする再利用。
- USE-MSC-BOOK-91: Mathematical Reviews と zbMATH の編集グループが共同刊行した Mathematics Subject Classification 2020。非営利目的での複製・翻案・共有。表示と継承条件を守り、追加制限を課さない。
- USE-MSC-COVERAGE-JSON: Mathematical Reviews と zbMATH の編集グループが共同刊行した Mathematics Subject Classification 2020。非営利目的での複製・翻案・共有。表示と継承条件を守り、追加制限を課さない。
- USE-MSC-COVERAGE-MD: Mathematical Reviews と zbMATH の編集グループが共同刊行した Mathematics Subject Classification 2020。非営利目的での複製・翻案・共有。表示と継承条件を守り、追加制限を課さない。
- USE-MSC-COVERAGE-VALIDATOR: Mathematical Reviews と zbMATH の編集グループが共同刊行した Mathematics Subject Classification 2020。非営利目的での複製・翻案・共有。表示と継承条件を守り、追加制限を課さない。
- USE-OSI-MIT-LICENSE: Open Source Initiative掲載のThe MIT License。本リポジトリの独自の文章、図、コードその他の対象をMIT Licenseで利用、複製、改変、頒布等できる。別途識別した第三者素材の条件は上書きしない。

## 問題・引用枠・図版の監査

- 問題・練習: 47ファイル。すべて自作として確認。
- Markdown引用枠: 23件（自作23件、適法な引用0件）。
- 追跡画像・PDF・文書・音声・動画: 85件。Markdown画像参照: 85件。
- Mermaid図: 1件。本書の依存関係から作成した自作図。

## 要確認素材の分離

要確認候補は0件です。将来の要確認素材は本体をGitへ追加せず、ローカルの quarantine/ へ隔離し、URL・理由・追跡先だけを記録します。

## 更新規則

1. 新規ファイル、図、問題、引用、第三者素材を追加する前にmetadata/rights.jsonへ登録する。
2. 通常ファイルの内容を変えたら、権利差分を再確認してGit blob OIDを更新する。検証がOIDの自動承認更新を行うことはない。
3. permissionには出典、ライセンス、帰属、改変、許諾範囲を記録し、quotationには引用範囲、目的、必要性、出典位置を記録する。
4. needs-reviewの素材本体は追跡しない。外部リンクは出典表示であり、複製許諾を意味しない。
5. 独自部分はMIT Licenseで提供し、第三者素材の個別条件と適用範囲を分離して維持する。
<!-- END GENERATED RIGHTS -->
