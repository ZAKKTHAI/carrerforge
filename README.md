# CareerForge

個人向けの企業分析・就職活動支援デスクトップアプリ。Tauri 2 + React + TypeScript + Tailwind CSS + Rust + PostgreSQL。

## 主な機能

- ダッシュボード
- プロフィール管理
- 企業・複数職種・求人情報の登録
- 企業情報の段落・文単位チャンク化
- **ユーザー自身が日本語で入力する5つの評価項目**
- 企業情報・求人・プロフィール・チャンク・評価項目を含むAI分析用JSONの出力
- 外部LLMが生成した分析JSONのインポート
- 根拠・不明情報・リスクの保存
- 応募管理、ESエディター、面接戦略の画面
- PostgreSQL上のEmbedding / Knowledge Graph拡張用テーブル

## 評価方式

固定の評価軸や数値の評価係数は使用しません。設定画面で5つの評価項目名と説明を日本語で自由に入力します。各項目は `criterion_1` 〜 `criterion_5` の内部IDで管理し、AIに渡すJSONには各項目の名前・説明を企業情報などと一緒に含めます。

AIは各項目を0〜100点で評価し、根拠がない場合は `score: null` / `status: "unknown"` とします。総合点は評価可能な項目の単純平均、情報充足率は評価可能な項目数÷5です。数値の重み付けはありません。

## 必要環境

- Node.js / npm
- Rust toolchain
- Tauri 2のLinux依存パッケージ（WebKitGTKなど）
- PostgreSQL

## 起動

```bash
npm install
```

PostgreSQLにデータベースを作成します。

```sql
CREATE DATABASE careerforge;
```

開発起動：

```bash
npm run tauri dev
```

フロントエンドのみの確認：

```bash
npm run dev
```

アプリ内の設定画面から `DATABASE_URL` を指定して「接続・スキーマ初期化」を実行してください。初回接続時にテーブルを作成します。

## AI分析の流れ

1. 設定画面で5つの評価項目名と観点を日本語入力して保存。
2. 企業・職種情報を登録。
3. 企業分析画面で追加の企業情報をチャンク化。
4. 「分析用JSONを生成」してコピー。
5. 外部LLMにJSONを渡し、指定された `output_schema` に従ってJSONを生成させる。
6. 返ってきたJSONを分析結果欄に貼り付けて保存。

分析用JSONの `evaluation_criteria` がユーザー定義の5項目、`output_schema.criteria` がAIの出力形式です。

## AI出力形式の概略

```json
{
  "criteria": {
    "criterion_1": {
      "criterion_name": "ユーザーが入力した評価項目名",
      "score": 85,
      "status": "assessed",
      "evidence": ["根拠となる原文"],
      "reason": "評価理由",
      "confidence": 0.9
    },
    "criterion_2": {
      "criterion_name": "2つ目の評価項目名",
      "score": null,
      "status": "unknown",
      "evidence": [],
      "reason": "判断できる情報がない",
      "confidence": 0
    }
  },
  "unknowns": [],
  "risks": []
}
```

`criterion_1` から `criterion_5` まで必ず出力してください。

## 現状の制約

- LLM APIとの直接接続は未実装。JSONの手動エクスポート・インポート方式。
- Embedding検索およびGraphRAGの推論処理は未実装。DB拡張用テーブルのみ。
- ES・面接画面は現段階では入力UI中心で、保存処理は今後の拡張対象。
# carrerforge
# carrerforge
# carrerforge
# carrerforge
# carrerforge
