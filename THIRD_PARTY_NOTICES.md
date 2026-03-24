# Third-Party Notices

## Included by Reference

This repository builds on third-party work that is fetched or referenced during image build time.

### 1. vLLM Docker image

- Name: `vllm/vllm-openai:v0.17.0-cu130`
- Source: <https://hub.docker.com/r/vllm/vllm-openai>
- Project: <https://github.com/vllm-project/vllm>
- License: Please confirm from the upstream project and container source before redistribution.

### 2. Patch source

- Name: `namake-taro/vllm-custom`
- Source: <https://github.com/namake-taro/vllm-custom>
- Referenced files:
  - `patches/vllm_all.patch`
  - `patches/flashinfer_cutlass_sfb_layout_fix.patch`
- README:
  - <https://github.com/namake-taro/vllm-custom/blob/master/README.md>
  - <https://github.com/namake-taro/vllm-custom/blob/master/README.ja.md>
- License status note:
  - As of 2026-03-23, this repository maintainer could not confirm an explicit LICENSE designation on the GitHub repository page.
  - Treat redistribution of the patch content or patched images as requiring extra care until upstream terms are confirmed.
  - If you plan to publish patched images broadly, contacting the upstream author is recommended.

## Maintainer Note

This repository is an unofficial packaging layer. Credit for the patch design, validation, and hardware-specific findings belongs to the original authors and maintainers of the upstream projects.

## Packaging Contribution Note

The packaging files in this repository, including the Dockerfile composition and explanatory documentation, were prepared with assistance from OpenAI Codex. That assistance does not change the ownership or attribution of upstream code, patches, or technical findings.
