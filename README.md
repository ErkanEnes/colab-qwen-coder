# Colab Qwen Coder

[![Open In Colab](https://colab.research.google.com/assets/colab-badge.svg)](https://colab.research.google.com/github/ErkanEnes/colab-qwen-coder/blob/main/colab-qwen-coder.ipynb)

Run open-weight **Qwen** coding models on **Google Colab** GPUs (`L4`, `A100`, `G4`, or `T4`) using prebuilt **`llama.cpp` (CUDA)** + a **Cloudflare Quick Tunnel**, and connect directly to **Aider** in your local VS Code or terminal. Your source code stays strictly on your own machine.

## Features

- **Automatic GPU Detection & Model Selection:** Detects available VRAM via `nvidia-smi` and picks a matching GGUF preset automatically (`AUTO` mode), with manual overrides in a Colab form dropdown.
- **Auto-Max VRAM Context Window:** Leaving `CONTEXT_SIZE = 0` runs `llama-server` with `-ngl 99 -fit on -fitt 1024 -fitc 16384 -c 0` to allocate the largest context window that fits 100% inside GPU VRAM (with a 1 GiB safety margin), then reads `/props` to print the actual allocated token count.
- **Coding-Friendly Sampling Defaults (No Loops, No Typos):**
  - `use_temperature: false` in Aider so Aider does not override `llama-server` with greedy `temperature: 0` (which triggers thinking loops).
  - `presence_penalty: 0.0`, `min_p: 0.05`, `temperature: 0.6` and **no DRY sampling**, preventing corruption of repeated code identifiers, file paths, and `SEARCH/REPLACE` blocks.
  - `--reasoning-budget 4096 --no-reasoning-preserve` prevents unbounded thinking traces from filling the context window.
  - `extra_body.reasoning_effort: medium` ensures LiteLLM forwards the parameter instead of dropping it, and keeps `/reasoning-effort low|medium|xhigh` working live inside Aider.
- **Live Server Telemetry:** Streams `llama-server` logs (`prompt processing`, `tok/s`, slot activity) directly to the Colab cell output.
- **Dynamic Free Port & API Key:** Automatically picks a free loopback port starting at `18080` (avoiding Colab's reserved `8080`) and protects the tunnel with a random per-session API key.

## GPU / Model / VRAM / Cost Table

| GPU | VRAM | Auto-Selected Model (`AUTO`) | Size | Est. Max Context (`0` = Auto) | Compute Units / Hr (approx.) | Hours per 100 Units | Notes |
| --- | --- | --- | --- | --- | --- | --- | --- |
| **`T4 GPU`** | 16 GB (~15 GB) | `Qwen3.8-27B Heretic IQ3_S` | 11.6 GiB | ~32K - 64K | ~1.0 - 1.8 | ~55 - 90 hrs | Cheapest, older/slower |
| **`L4 GPU`** *(Recommended)* | 24 GB (~22.5 GB) | `Qwen3.8-27B Heretic Q4_K_M` | 15.4 GiB | ~96K - 140K | ~2.7 - 4.5 | ~22 - 36 hrs | Best daily coding price/perf |
| **`A100 40G`** | 40 GB | `Qwen3.8-27B Heretic Q8_0` | 26.6 GiB | ~160K - 262K | ~11 - 13 | ~7 - 9 hrs | Near-lossless 8-bit 27B |
| **`A100 80G`** | 80 GB | `Qwen3-Coder-Next Heretic Q6_K` | 61.8 GiB | ~128K - 262K | ~13 - 15 | ~6 - 8 hrs | Heavy coding MoE |
| **`G4 GPU`** *(RTX PRO 6000)* | 96 GB | `Qwen3-Coder-Next Heretic Q6_K` | 61.8 GiB | ~196K - 262K | ~6.5 - 11 | ~9 - 15 hrs | Best heavy-work value (often busy) |

*Manual L4 alternatives available in `MODEL_PRESET`: `Qwen3.8-27B Heretic Q5_K_M` (`17.9 GiB`) and `Qwen3.6-35B-A3B Heretic Q4_K_M` (`20.3 GiB`, MoE).*

## Repository Layout

```text
colab-qwen-coder/
├── README.md
├── LICENSE
├── .gitignore
├── colab-qwen-coder.ipynb
├── config/
│   ├── aider.model.settings.yml
│   └── aider.model.metadata.json
└── scripts/
    ├── start-aider-colab.bat
    ├── start-aider-colab.sh
    ├── install-config.ps1
    └── install-config.sh
```

## Quickstart (3 Steps)

### 1. Install Aider & Config on Your Local Machine

Install [Aider](https://aider.chat/) (Python 3.12 recommended):

```sh
python -m pip install aider-install
aider-install
```

Then install the Aider model configuration (existing files are automatically backed up with a timestamp):

**Windows (PowerShell):**
```powershell
.\scripts\install-config.ps1
```

**macOS / Linux:**
```bash
chmod +x scripts/*.sh
./scripts/install-config.sh
```

### 2. Launch the Server on Google Colab

1. Open [Google Colab](https://colab.research.google.com/) and upload `colab-qwen-coder.ipynb`.
2. Go to **Runtime → Change runtime type**, choose **`L4 GPU`** (or `A100` / `G4`), keep **High-RAM** turned off, and click **Save**.
3. Run **Runtime → Run all**.
4. Wait until Cell 3 prints the connection banner with your temporary `https://*.trycloudflare.com` URL, `API KEY`, and allocated context size. Keep the Colab tab open while coding.

### 3. Connect Aider From Any Local Project Folder

**Windows (PowerShell / VS Code Terminal):**
```bat
C:\path\to\colab-qwen-coder\scripts\start-aider-colab.bat <URL> <API_KEY>
```

**macOS / Linux:**
```bash
/path/to/colab-qwen-coder/scripts/start-aider-colab.sh <URL> <API_KEY>
```

*(Running the launcher with no arguments will prompt you interactively for the URL and API key.)*

## Useful Aider Tips

- **Switch reasoning depth live** without restarting:
  - `/reasoning-effort low` — fastest responses
  - `/reasoning-effort medium` — balanced default
  - `/reasoning-effort xhigh` — deepest reasoning
- **Keep context clean:** Don't `/add` an entire large repository at once. Start with `/ask` using Aider's repo map, inspect relevant files with `/read-only`, and `/add` only the files you want edited. Use `/tokens` to check usage and `/clear` between tasks.
- **Reconnect after restarting Cell 3:** Append `--restore-chat-history` to the launcher command if you want to keep your previous chat history.

## Cost-Saving & Troubleshooting

- **Turn off High-RAM:** Models run entirely inside GPU VRAM; extra system RAM does not improve speed and may burn extra Compute Units.
- **Stop & delete runtime when done:** Always click **Runtime → Disconnect and delete runtime** when finished so Colab does not keep consuming Compute Units.
- **Port conflict on Colab:** Colab reserves port `8080`, so the notebook automatically picks a free port starting at `18080`.
- **Disclaimer:** Model files are downloaded directly from Hugging Face and are governed by their respective upstream licenses and terms.

## License

[PolyForm Noncommercial License 1.0.0](LICENSE) — free for personal, educational, and noncommercial use; commercial use and commercial redistribution are not permitted.

Required Notice: Copyright (c) 2026 ErkanEnes (https://github.com/ErkanEnes/colab-qwen-coder)
