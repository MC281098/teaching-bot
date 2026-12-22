# Teaching Bot – Automated Tutoring Infrastructure (n8n + Gotenberg)

Self-hosted, multi-container automation stack powering a Telegram tutoring assistant. Designed to process voice and text inputs with AI, handle conditional routing and custom JavaScript logic, and generate printable PDF worksheets on the fly.

> **Security & Privacy Note:** This repository contains the sanitized infrastructure template only. Production `n8n` workflow exports, API credentials, bot tokens, `ngrok` domains, and any student-related data are intentionally excluded.

## Architecture

```mermaid
flowchart LR
    U[Telegram User] -->|HTTPS Webhook| N[ngrok Tunnel]
    N --> N8N[n8n Container :5678]
    N8N --> AI[Gemini AI & Audio Transcription]
    N8N --> JS[JavaScript Processing & Routing]
    JS --> G[Gotenberg Container :3000 internal]
    G -->|Rendered PDF| N8N
    N8N -->|Reply / Document| U
```

## Key Components

- **Workflow Automation (`n8n`):** Orchestrates incoming Telegram updates (`get file`), audio transcription (`Transcribe a recording`), conditional routing (`If`), custom JavaScript processing (`Code in JavaScript`), file conversion, and replies.
- **Internal PDF Rendering (`gotenberg:8`):** Converts HTML/text outputs into PDF documents via internal Docker networking (`http://gotenberg:3000`). **No host ports are exposed** for Gotenberg.
- **Persistent Storage (`n8n_data`):** Named Docker volume keeps workflow data separate from the repository.
- **Webhook Tunneling (`start-ngrok.bat`):** Windows auto-restart wrapper script that reads the static `ngrok` domain from a local `.env` file and forwards HTTPS webhooks to port `5678`.

## Tech Stack

- **Infrastructure:** Docker, Docker Compose
- **Automation & Services:** n8n, Gotenberg 8 (LibreOffice / Chromium PDF engines), ngrok
- **Scripting & Integration:** Batch (Windows), JavaScript (inside n8n), Telegram Bot API, Gemini API

## Quick Start (Windows)

1. **Copy the environment template:**
   ```powershell
   copy .env.example .env
   ```
   Edit `.env` and set your static `NGROK_DOMAIN` (without `https://`).
2. **Start the Docker stack:**
   ```powershell
   docker compose up -d
   ```
3. **Start the webhook tunnel:**
   Run `start-ngrok.bat` to expose port `5678` via `ngrok`.
4. **Configure `n8n`:**
   Open `http://localhost:5678`, add your own Telegram Bot and Gemini API credentials inside `n8n`, and import or build your workflow pointing PDF conversion requests to `http://gotenberg:3000`.