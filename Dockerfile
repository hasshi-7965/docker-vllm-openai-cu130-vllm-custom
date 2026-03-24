ARG BASE_IMAGE=vllm/vllm-openai:v0.17.0-cu130
FROM ${BASE_IMAGE}

ARG VLLM_CUSTOM_REF=master
ARG VLLM_CUSTOM_RAW_BASE=https://raw.githubusercontent.com/namake-taro/vllm-custom/${VLLM_CUSTOM_REF}

LABEL org.opencontainers.image.title="vllm-openai-cu130 with vllm-custom patches"
LABEL org.opencontainers.image.description="Derived image based on vllm/vllm-openai:v0.17.0-cu130 with patches from namake-taro/vllm-custom applied at build time."
LABEL org.opencontainers.image.base.name="vllm/vllm-openai:v0.17.0-cu130"
LABEL org.opencontainers.image.source="https://github.com/hasshi-7965/docker-vllm-openai-cu130-vllm-custom"
LABEL io.github.hasshi-7965.vllm-custom.patch-repo="https://github.com/namake-taro/vllm-custom"
LABEL io.github.hasshi-7965.vllm-custom.patch-ref="${VLLM_CUSTOM_REF}"
SHELL ["/bin/bash", "-o", "pipefail", "-c"]

RUN apt-get update \
    && if apt-cache show libcublas-dev-13-0 >/dev/null 2>&1; then \
        apt-get install -y --no-install-recommends ca-certificates curl patch libcublas-dev-13-0; \
    elif apt-cache show libcublas-dev >/dev/null 2>&1; then \
        apt-get install -y --no-install-recommends ca-certificates curl patch libcublas-dev; \
    elif apt-cache show cuda-toolkit-13-0 >/dev/null 2>&1; then \
        apt-get install -y --no-install-recommends ca-certificates curl patch cuda-toolkit-13-0; \
    else \
        echo "Unable to find a package providing cublasLt.h in apt repositories" >&2; \
        exit 1; \
    fi \
    && cublas_header="$(find /usr /usr/local -path '*cublasLt.h' -print -quit 2>/dev/null || true)" \
    && if [ -z "${cublas_header}" ]; then \
        echo "Installed packages did not provide cublasLt.h" >&2; \
        exit 1; \
    fi \
    && mkdir -p /usr/local/cuda/include \
    && ln -sf "${cublas_header}" /usr/local/cuda/include/cublasLt.h \
    && rm -rf /var/lib/apt/lists/*

RUN set -eux; \
    temp_dir="$(mktemp -d)"; \
    fetch_patch() { \
        local url="$1"; \
        local output="$2"; \
        curl --fail --show-error --silent --location \
            --retry 5 \
            --retry-delay 5 \
            --retry-all-errors \
            --connect-timeout 30 \
            --max-time 600 \
            "$url" -o "$output"; \
    }; \
    fetch_patch "${VLLM_CUSTOM_RAW_BASE}/patches/vllm_all.patch" "${temp_dir}/vllm_all.patch"; \
    site_packages="$(python3 -c "import site; from pathlib import Path; print(next(candidate for candidate in site.getsitepackages() if (Path(candidate) / 'vllm').exists()))")"; \
    cd "${site_packages}"; \
    patch -p0 < "${temp_dir}/vllm_all.patch"; \
    if [ -d "flashinfer" ] && fetch_patch "${VLLM_CUSTOM_RAW_BASE}/patches/flashinfer_cutlass_sfb_layout_fix.patch" "${temp_dir}/flashinfer_cutlass_sfb_layout_fix.patch"; then \
        patch -p0 < "${temp_dir}/flashinfer_cutlass_sfb_layout_fix.patch"; \
    else \
        echo "Skipping optional flashinfer patch"; \
    fi; \
    rm -rf "${temp_dir}" /root/.cache/pip
