# vLLM OpenAI CU130 image with `vllm-custom` patches

`vllm/vllm-openai:v0.17.0-cu130` をベースに、[`namake-taro/vllm-custom`](https://github.com/namake-taro/vllm-custom/) のパッチをビルド時に適用した非公式 Docker イメージです。

主目的は、元リポジトリで公開されている修正を Docker ベースで再利用しやすくすることです。このリポジトリは upstream の成果に強く依拠しており、価値の中心はパッチ作者の検証と実装にあります。

## Important Notice

このリポジトリは非公式の派生パッケージングです。`vllm` 本体および `namake-taro/vllm-custom` の公式配布物ではありません。

2026-03-23 時点で、`namake-taro/vllm-custom` リポジトリについて GitHub 上で明示的な LICENSE 表記を確認できていません。そのため、このリポジトリではパッチファイル自体を同梱せず、ビルド時に upstream から取得する構成を採っています。

`Dockerfile` や説明文の公開と比べると、パッチ適用済みイメージの再配布にはより慎重さが必要です。継続的に public 配布する場合は、元作者の意向確認を強くおすすめします。

## Respect and Attribution

このイメージは以下の成果物の上に成り立っています。

- ベースイメージ: [`vllm/vllm-openai:v0.17.0-cu130`](https://hub.docker.com/r/vllm/vllm-openai)
- 適用するパッチ: [`namake-taro/vllm-custom`](https://github.com/namake-taro/vllm-custom/)

とくに `namake-taro/vllm-custom` では、DGX Spark / SM121 向けの MXFP4 周辺最適化や不具合修正が公開されています。利用前に元リポジトリの README をぜひ確認してください。

- English README: <https://github.com/namake-taro/vllm-custom/blob/master/README.md>
- 日本語 README: <https://github.com/namake-taro/vllm-custom/blob/master/README.ja.md>

このリポジトリは非公式です。パッチ内容そのものの説明、性能値、対応ハードウェア条件については、元リポジトリの記述を優先してください。もし upstream の意図と異なる説明や誤りを見つけた場合は、このリポジトリ側での表現を修正すべきものとして扱います。

このリポジトリで `namake-taro/vllm-custom` を知るきっかけの一つになった記事として、以下にも感謝します。

- karaage0703, "DGX Sparkで色々なローカルLLMを動かした比較結果"
  <https://zenn.dev/karaage0703/articles/fcca40c614dffd>

## What This Repository Contains

- `Dockerfile`
  `vllm/vllm-openai:v0.17.0-cu130` に対して、ビルド時に raw GitHub URL からパッチを取得して適用します。あわせて `flashinfer` の JIT ビルドで必要になる `cublasLt.h` を使えるよう、CUDA 開発ヘッダも追加します。
- `THIRD_PARTY_NOTICES.md`
  参照している upstream / patch source の情報をまとめています。

パッチファイル自体はこのリポジトリには同梱していません。ビルド時に取得することで、どの upstream を参照しているかが分かりやすい構成にしています。

## Build

```bash
docker build -t vllm-openai:v0.17.0-cu130-vllm-custom .
```

特定のブランチやコミット相当を使いたい場合は `VLLM_CUSTOM_REF` を変更してください。公開運用では、再現性のために `master` ではなくコミット SHA を指定するのがおすすめです。

```bash
docker build \
  --build-arg VLLM_CUSTOM_REF=master \
  -t vllm-openai:v0.17.0-cu130-vllm-custom .
```

## Run Example

```bash
docker run --rm --gpus all -p 8000:8000 \
  -v /path/to/hf-cache:/root/.cache/huggingface \
  vllm-openai:v0.17.0-cu130-vllm-custom \
  --model openai/gpt-oss-120b
```

必要な起動オプションはモデルや環境に応じて調整してください。DGX Spark / SM121 向けのチューニングや注意点は、元リポジトリの README を参照するのが確実です。

## Notes

- `flashinfer_cutlass_sfb_layout_fix.patch` は `flashinfer` が存在し、かつ取得に成功した場合のみ適用します。
- `vllm_all.patch` の取得にはリトライを入れていますが、ビルド環境から GitHub Raw へ疎通できる必要があります。
- `mxfp4` と `flashinfer` の組み合わせでは、実行時 JIT ビルドのために `cublasLt.h` を含む CUDA 開発ヘッダが必要です。このイメージではその前提を満たすための追加パッケージ導入を行っています。
- ベースイメージ更新や upstream 側の変更でパッチが当たらなくなる可能性があります。
- 公開前に `LABEL org.opencontainers.image.source` を自分の GitHub リポジトリ URL に更新してください。
- public 配布時は、完成済みイメージの配布可否を upstream 側のライセンスや意向に照らして再確認してください。

## License and Upstream Notices

このリポジトリ自身の説明文や補助ファイルの扱いは、必要に応じて任意のライセンスで公開してください。ただし、実際に参照・適用している upstream / patch source にはそれぞれ独自のライセンスや利用条件があります。

詳細は `THIRD_PARTY_NOTICES.md` を確認してください。

## Repository Maintenance

このリポジトリの Dockerfile 構成、README、third-party notice 文書の初稿整備には OpenAI Codex を利用しています。実際のパッチ実装、最適化内容、ハードウェア知見の価値は upstream authors に帰属します。
