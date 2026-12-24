# Fumibashi

**Fumibashi** — the letter-bridge. A locked-down Kubernetes image of [Proton Mail Bridge](https://proton.me/mail/bridge): official Bridge on one side, ClusterIP IMAP/SMTP on the other for a household agent. Not a sidecar inside Hermes.

Sister household surface to [Harlond](https://github.com/DataKnifeAI/harlond) (quay I/O). Harlond stays the client later. This repo is the Bridge image and the example policies.

```
Proton Mail  →  official Bridge (this image)  →  ClusterIP IMAP/SMTP
                                              →  only the agent namespace
```

GitHub: <https://github.com/DataKnifeAI/fumibashi>
GitLab mirror: `dk-raas/dkai/tools/fumibashi` (Harbor `library/fumibashi` after publish).

## Status

GitHub mirrors to GitLab; GitLab publishes to Harbor. Dockerfile pins Proton Mail Bridge 3.27.2-1 from proton.me with sha256. No kubectl deploy include yet — no live Deployment, and catalog deploy is prd-apps. GitOps overlay is the apply path. Login to Bridge is still a cluster secret, not this repo. The image starts a session bus and Secret Service, then the core `bridge` binary (not the GUI launcher).

Skip-graphic: no README hero yet.

## What is public

- Dockerfile that installs official Bridge (pin TBD)
- Example kustomize: own namespace, ClusterIP only, NetworkPolicy
- Threat model below

Do **not** commit Proton login, Bridge IMAP passwords, kubeconfig, or live hostnames.

## Threat model

Bridge decrypts mail in the cluster. Anyone who owns that node owns decrypted mail. A break of the Hermes extra-space pod must not own Bridge: separate namespace, separate service account, no shared volumes, no ingress, no NodePort. NetworkPolicy allows IMAP/SMTP only from the agent namespace.

This is as far as Kubernetes isolation goes. Prefer a VM in-cluster if you want a kernel boundary.

## Deploy sketch

Examples under `deploy/kustomize`. Overlay values (namespace of the agent, image tag) live in GitOps, not here.

## License

Apache-2.0 — see [LICENSE](LICENSE). Proton Mail Bridge remains Proton’s software; this repo only packages and constrains it.
