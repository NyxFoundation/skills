---
name: meishi
description: |
  名刺画像を受け取った際の読取と登録フロー。Notion Business Card DB にテキスト情報と画像を登録する。
  トリガー: ユーザー入力に「meishi」が含まれる、または名刺画像が添付される。
version: 1.1.0
author: gohan
license: MIT
platforms: [linux, macos]
metadata:
  hermes:
    tags: [notion, business-card, ocr, workflow]
---

# 名刺登録フロー（meishi）

## トリガー条件
- ユーザーのメッセージに「meishi」が含まれる
- または名刺/ビジネスカード画像が添付される

## 対象データベース

登録依頼時は notion_temp で Business Card DB と項目を確認する。

## DBスキーマ

| プロパティ | 型 | 必須 |
|-----------|-----|------|
| Name | title | ✅ |
| Company | rich_text | 任意 |
| Company_EN | rich_text | 任意 |
| Department | rich_text | 任意 |
| Job | rich_text | 任意 |
| 担当メンバー | rich_text | 任意（交換した弊社担当者を記載） |
| Name_EN | rich_text | 任意 |
| Phone | phone_number | 任意 |
| Email | email | 任意 |
| URL | url | 任意 |
| When | date | 任意 |
| Status | status | 任意（デフォルト: 未連絡） |
| Memo | rich_text | 任意 |

## 実行手順

画像から氏名、会社、役職、連絡先を読み、不明箇所を推測で埋めない。読取だけの依頼では保存しない。登録時は本人名と所属、メールで重複を確認し、依頼された項目だけを登録する。画像添付が利用できない場合は未添付と伝える。作成後にページを再取得して確認する。
