# Claude 個人設定（WithMate用）

`natumekazuki/.claude` は、WithMate で使う共通作業規約の Claude 向け配布先であり、Claude 固有の設定例と Hook を管理する。作業時の入口は [CLAUDE.md](CLAUDE.md)。Claude 単体 CLI・アプリを作業環境には使わない。

## 構成

| 探したいもの | 場所 |
| --- | --- |
| 作業中の判断・条件付き参照 | [共通入口](CLAUDE.md)、[用途別ガイド](docs/guides/) |
| 専門手順・実行時リマインド | [配布Skill](skills/)、[設定例とhook登録](settings.example.json)・[スクリプト](hooks/) |
| 記入例・履歴 | [記入例](templates/)、[ADR](docs/adr/)、[リリースノート](docs/releases/README.md) |

## 管理先とリリース境界

他のプロジェクトでも参照する `CLAUDE.md` や用途別ガイドには、共通の作業規約だけを記載する。本リポジトリ固有の保守手順は、この README に置く。

- 課題・残件の管理先は [GitHub Issues](https://github.com/natumekazuki/.claude/issues)（外部書き込みは共通入口の承認範囲に従う）。統合先は `master`。
- `vMAJOR.MINOR.PATCH` タグが指すコミットを配布版とし、維持対象は各タグのリリースノートで明示した契約と配布 Skill 名・配置入口とする。破壊的な契約変更は major、互換な変更は minor／patch を上げ、[一覧](docs/releases/README.md) と版別ノートおよび GitHub Release を揃える。
- WithMate の変更を共通規約に反映するときは、前回の確認版から対象版まで、途中のプレビューも含めて変更点を照合する。確認した WithMate の版の範囲と反映内容を、本リポジトリの版別リリースノートに記録する。
- `.gitignore` は許可リスト方式とし、実設定（`settings.json`）・認証・履歴・ローカル生成物は追跡しない。新規配布物を足すときは `.gitignore` で対象のみ許可し、`git check-ignore -v --no-index -- <path>` と `git ls-files -z | git check-ignore -z --no-index --stdin` で誤除外がないことを確認する。

### 版更新のマージ後

1. 版更新が `master` に入った実際の統合コミットの SHA を特定する。PR の作業ブランチの先端や後日の `master` の先端で代用せず、実際に入った変更をレビュー済みの全差分と照合し、対象版・リリース一覧・版別ノートが一致することを確認する。PR と統合後の CI の結果を確認し、チェックなしと成功を区別する。
2. マージの承認とは別に、対象版のタグ作成・push と GitHub Release 公開の明示承認を得る。ローカルと `origin` の同名タグ（注釈付きタグは参照先のコミットまで）と、公開済みの Release・下書きを確認する。承認がなければ対象の操作は行わない。不一致、CI の失敗、未確認事項や判断待ち、下書きがあれば、上書き・タグの付け替え・下書きの公開をせず、該当分を保留して相談する。
3. 一致するタグや Release は再作成しない。タグが `origin` にだけあれば対象タグだけを取得し、どちらにもなければ統合コミットに注釈付きタグを作る。`origin` にない対象タグだけを通常の push で送る。`origin` のタグが統合コミットを指すことを確認してから、Release が未公開ならタグ名をタイトル、該当版のノートを本文にして公開する。
4. 公開後は、ローカルと `origin` のタグの参照先、公開版・本文・URL・Latest の表示が想定どおりかを再確認する。版・統合コミットの SHA・CI の結果・タグと公開の結果・公開 URL・残件を報告する。

## プロバイダー共通の規約と固有の設定

Codex・Claude・OpenCode・Gemini で共通に使う作業規約・用途別ガイド・テンプレート・共通 Skill は、`.codex` を正本とし、各プロバイダーで共通部分の内容を一致させる。入口ファイル名・ホームパス・設定形式・Skill frontmatter の自動起動制御キー・Hook・モデル指示などは、各プロバイダーの契約に合わせる。認証・実設定・WithMate が供給する一時接続情報・managed Skill は同期しない。

## WithMateでの配置と設定

配置先は OS ユーザーホーム直下の `~/.claude/`。WithMate の運用手順は `v10.0.0-preview.1` の契約を前提とする。

- `CLAUDE.md`、`docs/guides/`、`templates/`、`skills/`、`hooks/` を同じ相対配置で揃える。
- `settings.json` には [settings.example.json](settings.example.json) から必要な項目を取り込み、`permissions.deny` の `Agent`／`Task`／`CronCreate`／`CronList`／`CronDelete`／`ScheduleWakeup` と `CLAUDE_CODE_DISABLE_EXPLORE_PLAN_AGENTS=1` で Claude 内蔵サブエージェント・スケジュール機能を無効化し、`autoMemoryEnabled: false` で auto memory を無効化する。モデル・Depth・Speed の選定は WithMate の `Selection Policy` と実カタログで行い、Session／Glossary MCP も WithMate が Turn ごとに供給する。
- 配布する Skill は [design-ui-information](skills/design-ui-information/)、[relaygraph](skills/relaygraph/)、および明示起動専用の [japanese-tech-writing-review](skills/japanese-tech-writing-review/)・[natural-japanese](skills/natural-japanese/)（`disable-model-invocation: true` を維持、権利表示は [NOTICE](skills/natural-japanese/NOTICE)・[LICENSE](skills/natural-japanese/LICENSE)）。

## 検証と pre-commit

[`.githooks/pre-commit`](.githooks/pre-commit) と [CI](.github/workflows/ci.yml) は `python -B -X utf8 scripts/check-repo.py` で差分検査（空白・競合マーカー・`scripts/check-repo.py` で追加・変更した関数・クラスの docstring）、`natural-japanese` 同梱スクリプトの構文・実行例、`settings.example.json` のサブエージェント・スケジュール拒否設定と `SessionStart` hook の入出力契約を検証する。手動確認は `python -B -X utf8 scripts/check-repo.py --staged`（または `--from master`、`--assets`）を使う。公開 CI にモデル実行や秘密情報は追加しない。
