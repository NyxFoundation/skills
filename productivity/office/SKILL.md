---
name: office
description: PowerPoint・Word・Excel・PDFの作成、修正、レビュー、変換。PPTXの講演資料、DOCXの提案書や契約書、XLSXの見積・工程・集計を同じ文体、根拠、数値で揃え、編集可能な原本と配布用ファイルを検証する。
---

# 資料制作の共通手順

## 原本を決める

対象のフォルダで最新の提出版、手修正、生成元、既存の生成コマンドを確認する。更新日時だけで正本を決めない。手修正版と再生成結果を比較して差異があれば、先に修正を生成元へ戻す。提出先指定の様式、数式、社名、契約条項、ノートは保つ。既存案件はそのビルドを優先する。新規では次の構成を使う。

- 本文・発表ノートの正本はMarkdown、金額・期日・工数は一つの表か構造化データに置く。見積の金額を本文やスライドに手で転記しない。丸め方、税区分、通貨、単位と対象期間を揃える。
- 案件の scripts/ に再生成手順、figures/ に図の正本とPNG、out/ に編集可能な原本と必要な配布版を置く。生成処理から公開・送付・外部更新を分ける。
- 作図は [visualization](../../presentation/visualization/SKILL.md) に従い、構成図をPlantUMLからPNGにする。写真・スクリーンショットと異なり、表・本文・数値はネイティブ要素を保つ。

## 文体と見せ方

文章は [NHE](../../creative/narrative-heat-engineering/SKILL.md) の [声](../../creative/narrative-heat-engineering/references/writing/voice.md)、[読みやすさ](../../creative/narrative-heat-engineering/references/writing/readability.md)、[日本語](../../creative/narrative-heat-engineering/references/writing/japanese.md) を先に読む。個人名義は本人の過去作、法人名義は同じ宛先の提出例を優先する。提案は [提案とWBS](../../creative/narrative-heat-engineering/references/formats/proposal/guide.md) の内容設計を参照する。生成手段は本書の形式別手順に揃える。

最初に相手の相談と判断事項を置き、その判断を支える根拠と条件を続ける。言い切りの短文を連ねず、誰が何をするかを明記する。技術名や抽象的な効能だけで章を作らない。例として同じ費用を伝える場合、Wordでは「初期設定と操作説明を合わせて10万円で承ります」、投影面では「初期設定・操作説明　10万円」、Excelでは費目と数量、単価、計算式を分ける。例の値を実案件に流用しない。

既存様式がなければ日本語はNoto Sans CJK JP、本文は濃紺、強調は青緑、罫線は薄い灰色を基本にする。対象環境の代替フォントも確認。色だけに意味を持たせない。

## 形式ごとの実装

|形式|新規の標準と確認事項|
|---|---|
|PPTX|[プレゼン制作](references/native-pptx-deck/guide.md)に従いpython-pptxで作る。1枚に一つの判断とその根拠を置き、補足は発表ノートへ。既存のネイティブOOXMLは手修正を保持して再構築。図以外の全面画像化を避ける。|
|DOCX|python-docxで段落スタイルと見出し階層を定義。表題の下に宛先、発行者、日付を置き、本文との間を空ける。指定書式は[原本記入](references/docx-proposal-filler/guide.md)を参照。条項変更は許可された箇所だけを比較する。|
|XLSX|openpyxlを使い、入力・計算・集計を分ける。金額と日付は型を保ち、入力規則・条件付き書式・印刷範囲を設定する。式の結果はコピーを再計算して明細と合計を独立に照合。元の式と参照先を再読込する。|
|PDF|配布版は元のOfficeファイルから生成。編集用原本を残す。受領PDFはテキストと表を抽出し、必要なページだけOCRを使う。署名・フォーム・スキャンは別扱いにする。|

## 検証

1. このディレクトリで `python3 scripts/check.py FILE...` を実行し、ZIP・XMLと未置換マーカー、式エラーを確認する。必須語句や変更禁止箇所、合計は案件別に追加検証する。
2. LibreOfficeの独立プロファイルで一時フォルダへPDF化する。PPTXは [描画手順](references/native-pptx-deck/references/build-and-delivery.md) を使う。全ページを画像で見て、表の切れ、改ページ、フォント、図の可読性を確認する。PDFの本文と元の値も比較する。
3. 原本・配布版の場所、確認した範囲、再現できなかった表示や計算を伝える。形式検査だけで見た目や数値を保証しない。

手元に local/office/context.md があれば実例と編集用ツールの索引も読む。
