# GitHub の調べ方

許可された連携ツールか認証済みの gh を使う。対象のホストとリポジトリを明示する。以下は GitHub.com での例。対象ごとに `repo` に確認済みの `owner/repo` を入れ、目的に合う照会だけ実行する。

```sh
gh issue list -R "$repo" --state open --limit 30 --json number,title,url,labels,milestone,updatedAt
gh pr list -R "$repo" --search 'review-requested:@me' --json number,title,url,isDraft,reviewDecision
gh pr list -R "$repo" --author '@me' --json number,title,url,isDraft,reviewDecision
gh pr list -R "$repo" --state merged --limit 15 --json title,url,mergedAt
gh run list -R "$repo" --status failure --limit 10 --json workflowName,headBranch,headSha,url
```

- Issue は目的、親子関係、期限、最新コメント、関連 PR を突き合わせる。実際の締め切りが本文にしかない場合もある。
- レビュー依頼はドラフト、最新の変更とレビュー、他者の承認、必要な承認条件を確認する。他者が承認済みでも本人の確認が必要かは運用次第。
- 失敗した実行は同じブランチの最新コミットと再実行結果を確認する。古い失敗を今の課題として出さない。

## 依存関係の保守

```sh
gh api --method GET "repos/$repo/dependabot/alerts" -f state=open --paginate --jq '.[] | [.dependency.package.name, .dependency.manifest_path, .security_advisory.severity, .html_url]'
gh pr list -R "$repo" --search 'author:app/renovate' --limit 30
gh pr list -R "$repo" --search 'author:app/dependabot' --limit 30
gh issue list -R "$repo" --search '"Dependency Dashboard" in:title'
```

アラートと更新 PR は別々に確認し、対象パッケージと利用箇所でまとめる。アラートが読めない場合は未確認とする。Bot 名が違う場合は現地の設定に合わせる。

更新の固定理由、除外、待機期間、承認待ち、自動マージの条件と CI を調べる。通常の待機と、人の対応が要る停止を区別する。更新を前提にせず、互換性や別の配備先への影響が判断を変える場合に掘り下げる。
