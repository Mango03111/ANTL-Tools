#!/bin/bash
set -euo pipefail

# vLLM Docker serve: Qwen4-35B-A3B-FP8 on 4x RTX 3090 with tensor parallelism
# NOTE: image must be v0.35.0-nq4 (v0.35.0 + nightly wheel 0.35.0rc1.dev616) —
#       the release v0.35.0 does NOT support the qwen4_moe architecture.
# Usage: bash /root/hyx/llm-launch-bash/qwen4/vllm-start-qwen4-35b-a3b-fp8-docker-tp4.sh
readonly CONTAINER_NAME="vllm-qwen4-35b-a3b-fp8"
readonly IMAGE_NAME="vllm/vllm-openai:v0.35.0-nq4"
readonly MODEL_DIR="/var/lib/docker/hyx/llm_model/Qwen4-35B-A3B-FP8"
readonly CONTAINER_MODEL_DIR="/models/Qwen4-35B-A3B-FP8"
# 8000 = production entry (was 8001 isolated validation)
readonly PORT=8000

if docker container inspect "${CONTAINER_NAME}" >/dev/null 2>&1; then
  if [[ "$(docker container inspect --format '{{.State.Running}}' "${CONTAINER_NAME}")" == "true" ]]; then
    printf 'Container %s is already running; stop it before recreating it with the current configuration.\n' "${CONTAINER_NAME}" >&2
    exit 1
  fi

  # Docker cannot update GPU or vLLM arguments on an existing container.
  docker container rm "${CONTAINER_NAME}" >/dev/null
fi

exec docker run --detach \
  --name "${CONTAINER_NAME}" \
  --restart unless-stopped \
  --gpus '"device=0,1,2,3"' \
  --ipc host \
  --env PYTORCH_CUDA_ALLOC_CONF=expandable_segments:True \
  --publish "${PORT}:8000" \
  --volume "${MODEL_DIR}:${CONTAINER_MODEL_DIR}:ro" \
  "${IMAGE_NAME}" \
  "${CONTAINER_MODEL_DIR}" \
  --host 0.0.0.0 \
  --port 8000 \
  --served-model-name qwen4-35b-a3b-fp8 \
  --trust-remote-code \
  --dtype auto \
  --kv-cache-dtype fp8 \
  --max-model-len 262144 \
  --max-num-batched-tokens 16384 \
  --max-num-seqs 8 \
  --gpu-memory-utilization 0.94 \
  --enable-prefix-caching \
  --enable-auto-tool-choice \
  --limit-mm-per-prompt.image 40 \
  --limit-mm-per-prompt.video 0 \
  --mm-processor-kwargs '{"max_pixels":2359296}' \
  --tool-call-parser qwen3_xml \
  --reasoning-parser qwen3 \
  --performance-mode balanced \
  --optimization-level 3 \
  --enable-chunked-prefill \
  --max-cudagraph-capture-size 32 \
  --speculative-config '{"method":"mtp","num_speculative_tokens":3}' \
  --tensor-parallel-size 4
