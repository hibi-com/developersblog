# Multi-Platform Blog Publisher

<p align="center">
  <a href="./README.md">English</a> |
  <a href="./README.ja.md">日本語</a>
</p>

マルチプラットフォームブログ自動公開システム。  
日本語でブログを執筆し、自動翻訳後、複数のプラットフォームに自動デプロイします。

## 🚀 機能

- **ドラフト作成**: GitHub Actionsから手動でテンプレートを選んでブログを作成し、Pull Requestを生成
- **プレビュー**: PRごとにプレビューサイトを自動デプロイ
- **記事管理**: 公開済み記事の非公開化・削除機能
- **マルチプラットフォームデプロイ**:
  - 🇯🇵 日本語: Qiita, Zenn, note
  - 🇺🇸 英語: dev.to, Medium, daily.dev

## 📁 ディレクトリ構造

```text
├── draft_entries/
│   ├── ja/          # 日本語ドラフト
│   └── en/          # 英語ドラフト（自動生成）
├── entries/
│   ├── ja/          # 公開済み日本語記事
│   └── en/          # 公開済み英語記事
├── templates/       # 記事テンプレート
├── images/          # 記事用画像（自動でCloudflare Imagesにアップロード）
│   └── yyyy/mm/dd/  # 日付ごとのディレクトリ
└── .github/
    ├── templates/   # プレビュー用HTMLテンプレート
    └── workflows/   # GitHub Actions ワークフロー
```

## 📝 テンプレート一覧

ドラフト作成時に以下のテンプレートから選択できます：

| テンプレート | 説明 | 用途 |
| ----------------- | ------------------ | -------------------------------------- |
| **tech-article** | 技術記事向け | 技術解説、ノウハウ共有 |
| **tutorial** | チュートリアル形式 | ハンズオン、ステップバイステップガイド |
| **review** | レビュー・紹介 | 製品/サービス/ツールのレビュー |
| **retrospective** | 振り返り | 月次振り返り、プロジェクト振り返り |
| **news** | お知らせ | リリースノート、アナウンス |
| **til** | Today I Learned | 日々の学び、小さな発見 |

### カスタムテンプレートの追加

`templates/` ディレクトリに新しいMarkdownファイルを追加することで、独自のテンプレートを作成できます。

テンプレート内で使用できる変数：

- `${TITLE}` - 記事タイトル
- `${DATE}` - 作成日（YYYY-MM-DD）
- `${SLUG}` - 記事のスラッグ（Stack Overflowタグ等に使用）

## 🔧 セットアップ

### 1. GitHub Pages の有効化

プレビュー機能を使用するには、GitHub Pagesを有効にしてください。

1. リポジトリの 「**Settings** > **Pages**」 を開く
2. **Source** で `gh-pages` ブランチを選択
3. **Save** をクリック

![github-pages-setup-image](./assets/github-pages-setup.png)

### 2. リポジトリのSecrets設定

GitHub リポジトリの 「Settings > Secrets and variables > Actions」 で以下のシークレットを設定してください。

![github-actions-secret-manager-setup-image](./assets/github-actions-secret-manager-setup.png)

#### 必須シークレット

| シークレット名 | 説明 | 取得方法 |
| ------------------------- | ----------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `OPENAI_API_KEY` | OpenAI API Key（翻訳用 | [OpenAI Platform](https://platform.openai.com/api-keys) </br> ![openai-api-key-get-image](./assets/openai-api-key-get.png) |
| `PAT_TOKEN` | Personal Access Token（検証用リポジトリ作成・削除用） | [GitHub Settings](https://github.com/settings/tokens) で `repo` 権限を付与して作成 </br> ![github-accesstoken-get-image](./assets/github-accesstoken-get.png) |
| `CLOUDFLARE_ACCOUNT_ID` | Cloudflare アカウントID | [Cloudflare Dashboard](https://dash.cloudflare.com/) の URL から取得 </br> ![cloudflare-account-id-get-image](./assets/cloudflare-account-id-get.png) |
| `CLOUDFLARE_API_TOKEN` | Cloudflare API Token | [API Tokens](https://dash.cloudflare.com/profile/api-tokens) で Images の編集権限を持つトークンを作成 </br> ![cloudflare-api-token-get-image](./assets/cloudflare-api-token-get.png) |
| `CLOUDFLARE_ACCOUNT_HASH` | Cloudflare Images アカウントハッシュ | 「Cloudflare Dashboard > Images > Overview」 で確認 </br> ![cloudflare-image-account-hash-get-image](./assets/Cloudflare-images-account-hash-get.png) |
| `QIITA_ACCESS_TOKEN` | Qiita アクセストークン | [Qiita 設定](https://qiita.com/settings/tokens/new) で `read_qiita` と `write_qiita` を有効にして作成 </br> ![qiita-accesstoken-get-image](./assets/qiita-accesstoken-get.png) |
| `NOTE_EMAIL` | note ログインメール | noteのアカウント |
| `NOTE_PASSWORD` | note ログインパスワード | noteのアカウント |
| `DEVTO_API_KEY` | dev.to API Key | [dev.to Settings](https://dev.to/settings/extensions) の API Keys セクション </br> ![devto-api-key-get-image](./assets/devto-api-key-get.png) |
| `MEDIUM_ACCESS_TOKEN` | Medium Integration Token | [Medium Settings](https://medium.com/me/settings/security) の Integration tokens </br> ![medium-accesstoken-get-image](./assets/medium-accesstoken-get.png) |
| `MEDIUM_USER_ID` | Medium User ID | API経由で取得（下記参照 |

### 3. Medium User ID の取得

![medium-user-id-get-image](./assets/medium-user-id-get.png)

```bash
curl -H "Authorization: Bearer YOUR_MEDIUM_ACCESS_TOKEN" \
  https://api.medium.com/v1/me
```

レスポンスの `data.id` が User ID です。

### 4. Zenn連携

Zennは GitHub リポジトリ連携による自動デプロイを使用します。

1. [Zenn](https://zenn.dev/) にログイン
2. [デプロイ設定](https://zenn.dev/dashboard/deploys) から GitHub連携を設定  
   ![zenn-account-link-for-github-image](./assets/zenn-account-link-for-github.png)
3. このリポジトリを連携

### 5. daily.dev連携

daily.devはRSSフィードまたは他プラットフォーム経由で記事を検出します。

1. dev.toまたはMediumに公開された記事は自動的に発見されます。
2. カスタムRSSフィードを登録する場合: https://daily.dev/submit-source

### 6. GitHubラベルの作成

リポジトリの **Settings** > **Labels** からラベルを作成してください。

#### システムラベル（必須）

| ラベル名 | 色 | 説明 |
| -------------- | --------- | -------------------- |
| `draft` | `#fbca04` | 📝 Draft article |
| `published` | `#0e8a16` | 🚀 Published article |
| `needs-review` | `#d93f0b` | 👀 Needs review |
| `wip` | `#1d76db` | 🚧 Work in progress |
| `japanese` | `#bc002d` | 🇯🇵 Japanese article |
| `english` | `#012169` | 🇺🇸 English article |

#### カテゴリラベル（任意）

PRに追加すると、記事の`categories`に自動同期されます。

| ラベル名 | 色 | 説明 |
| ---------------- | --------- | -------------- |
| `javascript` | `#f1e05a` | JavaScript |
| `typescript` | `#3178c6` | TypeScript |
| `react` | `#61dafb` | React |
| `nextjs` | `#000000` | Next.js |
| `nodejs` | `#339933` | Node.js |
| `python` | `#3776ab` | Python |
| `devops` | `#326ce5` | DevOps |
| `github-actions` | `#2088ff` | GitHub Actions |
| `docker` | `#2496ed` | Docker |
| `aws` | `#ff9900` | AWS |
| `database` | `#336791` | Database |
| `security` | `#d73a4a` | Security |
| `performance` | `#7057ff` | Performance |
| `testing` | `#0e8a16` | Testing |
| `career` | `#e99695` | Career |
| `learning` | `#bfdadc` | Learning / TIL |

## 📝 執筆フロー

```text
┌─────────────────────────────────────────────────────────────────┐
│  1. Actions から「Create Blog Draft and PR」を実行             　　　│
│     → テンプレート選択 → ドラフト作成 → PR自動生成           　　　　　　│
│     → [オプション] 検証用リポジトリも自動作成   　　　　　　　　　　　　　　│
└─────────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────────┐
│  2. プレビューサイトで確認しながら執筆                          　　　　│
│     → 画像追加 → 自動でCloudflare Imagesにアップロード    　　　　　　　│
│     → ラベル追加 → 自動でcategoriesに同期      　　　　　　　　　　　　　│
│     → CI（textlint, markdownlint, cspell等）で品質チェック　　　　　　│
│     → 英語に自動翻訳                                　　　　　　　　　│
└─────────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────────┐
│  3. レビュー承認 → 記事ステータスが公開可能に変更     　　　　　　　　　　　│
└─────────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────────┐
│  4. PR マージ → 各プラットフォームに自動デプロイ            　　　　　　　│
│     🇯🇵 日本語 → Qiita, Zenn, note             　　　　　　　　　　　　│
│     🇺🇸 英語   → dev.to, Medium, daily.dev                　　　　　│
└─────────────────────────────────────────────────────────────────┘
```

### 1. ドラフト作成

1. **Actions** タブを開く
2. **Create Blog Draft** を選択
3. **Run workflow** をクリック
4. 以下を入力:
   - **ブログタイトル**: 記事のタイトル
   - **スラッグ**: ファイル名用（英数字とハイフン）
   - **テンプレート**: 記事の種類に合わせて選択
   - **検証用リポジトリを作成する**: サンプルコード用リポジトリが必要な場合はチェック
   - **検証用リポジトリのテンプレート**: テンプレートリポジトリを指定（空欄で空のリポジトリ）

### 2. 執筆

1. 作成されたPull Requestを確認
2. **プレビューURL** がコメントで通知されるので、確認しながら執筆
3. `draft_entries/ja/` 内のMarkdownファイルを編集
4. 画像を `images/YYYY-MM-DD/` に追加（自動でCDNにアップロード）
5. PRにラベルを追加（自動でcategoriesに同期）
6. プッシュすると自動で:
   - プレビューサイトが更新
   - CI（textlint, markdownlint, cspell, prettier）による品質チェック
   - 英語への自動翻訳（`draft_entries/en/` に保存）

### 3. レビュー＆承認

1. 日本語・英語両方の内容をプレビューで確認
2. CIエラーを修正
3. レビューで **Approve** すると、記事ステータスが自動で「公開可能」に変更

### 4. マージ＆自動デプロイ

PRをマージすると、`draft: false` の記事のみが自動的に以下のプラットフォームにデプロイされます：

- 🇯🇵 **日本語**: Qiita, Zenn, note
- 🇺🇸 **英語**: dev.to, Medium, daily.dev

## 📦 記事の管理

### 記事を非公開にする

公開済みの記事を一時的に非公開にしてドラフトに戻すことができます。

1. **Actions** タブを開く
2. **Unpublish Article (Move to Draft)** を選択
3. 以下を入力:
   - **article_path**: 記事のパス（例: `entries/ja/2024-01-01-my-article.md`）
   - **reason**: 非公開にする理由（任意）

**動作内容:**

- `entries/` → `draft_entries/` に移動
- front matterの `draft: false` → `draft: true` に変更
- Qiitaの記事を限定公開に変更
- dev.toの記事を下書きに変更

### 記事を削除する

記事と関連するすべてのリソースを削除できます。

1. **Actions** タブを開く
2. **Delete Article** を選択
3. 以下を入力:
   - **article_path**: 記事のパス
   - **delete_sample_repo**: 検証用リポジトリも削除する場合はチェック
   - **confirm**: `DELETE` と入力（削除確認）

**削除されるもの:**

- 記事ファイル（日本語・英語両方）
- ローカル画像ファイル
- Cloudflare Imagesの画像
- 各プラットフォームの記事（Qiita, dev.to）
- 検証用リポジトリ（オプション）

> ⚠️ **この操作は元に戻せません。**

## 💬 質問・フィードバック

記事に関する質問は [Stack Overflow](https://stackoverflow.com/) で受け付けています。  
各記事にはStack Overflow用のタグ（記事のスラッグ）が設定されています。質問する際はそのタグを使用してください。

## 🛠️ ワークフロー一覧

### ドラフト・執筆

| ワークフロー | トリガー | 説明 |
| ---------------------- | --------------------------- | ---------------------------------------------------------- |
| `create-draft.yaml` | 手動（workflow_dispatch | テンプレートからドラフト作成とPR作成、検証用リポジトリ作成 |
| `upload-images.yaml` | PR（images/\*\*） | 画像をCloudflare Imagesにアップロード |
| `sync-labels.yaml` | PR（labeled/unlabeled | ラベルをcategoriesに同期 |
| `preview.yaml` | PR（draft_entries/\*\*） | プレビューサイトのデプロイ |
| `translate-draft.yaml` | PR（draft_entries/ja/\*\*） | 日本語→英語翻訳 |
| `publish-draft.yaml` | PRレビュー承認時 | ドラフト→公開可能に変更 |

### CI

| ワークフロー | トリガー | 説明 |
| ------------ | ------------------------ | ---------------------------------------------------------------------- |
| `ci.yml` | PR（draft_entries/\*\*） | textlint, markdownlint, cspell, prettierによる品質チェック |

### デプロイ

| ワークフロー | トリガー | 説明 |
| ---------------------- | -------------- | ----------------------------------- |
| `deploy-japanese.yaml` | push to master | Qiita, Zenn, noteへデプロイ |
| `deploy-english.yaml` | push to master | dev.to, Medium, daily.devへデプロイ |

### 記事管理

| ワークフロー | トリガー | 説明 |
| ------------------------ | ------------------------- | -------------------------------- |
| `unpublish-article.yaml` | 手動（workflow_dispatch） | 記事を非公開にしてドラフトに戻す |
| `delete-article.yaml` | 手動（workflow_dispatch） | 記事と関連リソースを削除 |

## 🔍 CI チェック内容

PRを作成すると、以下のチェックが自動実行されます：

| チェック | ツール | 説明 |
| ------------ | ------------ | -------------------------------- |
| 日本語文章 | textlint | 技術文章向けの日本語チェック |
| Markdown構文 | markdownlint | Markdownの構文・スタイルチェック |
| スペル | cspell | 英単語のスペルチェック |
| フォーマット | prettier | コードフォーマットチェック |

### ローカルでの実行

```bash
npm run lint
```

## ⚙️ カスタマイズ

### テンプレートのカスタマイズ

`templates/` ディレクトリ内のファイルを編集するか、新しいテンプレートを追加できます。

### 翻訳プロンプトの調整

`translate-draft.yaml` 内のシステムプロンプトを編集して翻訳スタイルをカスタマイズできます。

### デプロイ先の追加

新しいプラットフォームを追加する場合、対応するワークフローファイルにジョブを追加してください。

### システムラベルの設定

`sync-labels.yaml` 内の `systemLabels` 配列を編集して、カテゴリに同期しないラベルを設定できます。

### Lint設定のカスタマイズ

| 設定ファイル | 説明 |
| -------------------- | -------------------------- |
| `.textlintrc` | textlintのルール設定 |
| `.markdownlint.json` | markdownlintのルール設定 |
| `.cspell.json` | cspellの辞書・除外設定 |
| `.prettierrc` | prettierのフォーマット設定 |

## 📋 トラブルシューティング

### プレビューが表示されない

- GitHub Pagesが有効になっているか確認
- `gh-pages` ブランチが存在するか確認

### 画像がアップロードされない

- Cloudflareのシークレットが正しく設定されているか確認
- 画像ファイルが `images/` ディレクトリに配置されているか確認

### カテゴリが同期されない

- PRにラベルが追加されているか確認
- ラベルがシステムラベル（`draft`, `blog` など）でないか確認

### 翻訳が実行されない

- `OPENAI_API_KEY` が正しく設定されているか確認
- PR の変更ファイルが `draft_entries/ja/` 内にあるか確認

### デプロイが失敗する

- 各プラットフォームのAPIキー/トークンが正しいか確認
- API制限に達していないか確認
- 記事のステータスが `draft: false` になっているか確認

### 検証用リポジトリが作成されない

- `PAT_TOKEN` が正しく設定されているか確認
- トークンに `repo` 権限が付与されているか確認

### CIエラー

- エラー内容を確認し、該当箇所を修正
- 修正不要な場合は各設定ファイルを調整

## 📞 お問い合わせ

Issues または Pull Requests でお気軽にどうぞ。
