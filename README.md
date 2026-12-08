# FINISH PASS

ゴール計測専用のシンプルな計測システム。スノーシューレースや少人数レース向け。

- 位置情報・途中計測なし。一斉スタート、ゴールはスタッフがボタンを押した瞬間のサーバー時刻で記録
- ゼッケン直接入力を推奨（QRはゼッケン番号読み取りの補助）
- 本番: https://finish-pass.pages.dev
- 設計書: SPEC.md / DECISIONS.md（finish-timing-system より）
- 技術: 単一HTML + Supabase + Cloudflare Pages
