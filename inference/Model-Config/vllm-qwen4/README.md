# vLLM Qwen4 启动参数

本文件夹存放 Qwen4 模型的 vLLM 推理服务启动脚本。

## 部署环境

- 硬件：**4 x RTX 3090**（24GB 显存），张量并行 `--tensor-parallel-size 4`
- 镜像：`vllm/vllm-openai:v0.35.0-nq4`（v0.35.0 + nightly wheel 0.35.0rc1.dev616，正式版 v0.35.0 不支持 qwen4_moe 架构）
- 模型：Qwen4-35B-A3B-FP8，服务端口 8000，served-model-name 为 `qwen4-35b-a3b-fp8`

## 脚本说明

| 脚本 | 说明 |
| --- | --- |
| `vllm-start-qwen4-35b-a3b-fp8-docker-tp4.sh` | Qwen4-35B-A3B-FP8 在 4x RTX 3090 上以 TP=4 部署，FP8 权重 + FP8 KV Cache，262144 上下文，MTP 投机解码（3 token） |

启动方式：

```bash
bash vllm-start-qwen4-35b-a3b-fp8-docker-tp4.sh
```
