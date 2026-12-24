# Agent instructions

Fumibashi: the letter-bridge — official Proton Mail Bridge as a Kubernetes
workload (ClusterIP IMAP/SMTP). Not a Hermes sidecar. Harlond is the client.

Follow org defaults: https://github.com/DataKnifeAI/.github/blob/main/AGENTS.md
Shared skills: https://github.com/DataKnifeAI/agent-skills

Do not add vendor-only instruction files (`CLAUDE.md`, `.cursorrules`, Copilot
copies, Cursor `.mdc`).

- Do not commit `.env`, Proton login, Bridge IMAP passwords, or live `secret.yaml`.
- Do not publish Ingress or NodePort for IMAP/SMTP.
- Pin Proton’s official Bridge artifact (checksum). Do not vendor a Hub fork.
- Do not put live cluster kubeconfig or home-lab hostnames in this public tree.
