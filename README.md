# 🐙 GitLab Local

[![License: Apache-2.0](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](https://github.com/gvatsal60/gitlab-local/blob/master/LICENSE)
[![GitHub pull-requests](https://img.shields.io/github/issues-pr/gvatsal60/gitlab-local.svg)](https://github.com/gvatsal60/gitlab-local/pulls)
[![GitHub Issues](https://img.shields.io/github/issues/gvatsal60/gitlab-local.svg)](https://github.com/gvatsal60/gitlab-local/issues)
[![GitHub forks](https://img.shields.io/github/forks/gvatsal60/gitlab-local.svg)](https://github.com/gvatsal60/gitlab-local/network/members)
[![GitHub stars](https://img.shields.io/github/stars/gvatsal60/gitlab-local.svg)](https://github.com/gvatsal60/gitlab-local/stargazers)

> 🚀 **Your own GitLab, on your own machine, in one command.**
> Run **GitLab CE** with an **auto-configured GitLab Runner** locally via **Docker Compose**, managed entirely from the **Makefile**.

## ✨ Highlights

- ⚡ **One command setup**: `make up` brings up GitLab CE, the runner, and the container registry.
- 🤖 **Zero-touch runner**: the instance runner registers itself, with no tokens to copy by hand.
- 📦 **Built-in container registry** on port `5050`.
- 🔐 **Secure defaults**: ports bind to `127.0.0.1`, and the runner bootstrap token is limited-scope and kept in a private volume.
- 🧰 **Makefile-driven**: logs, health checks, shells, and runner management are one `make` away.
- 💾 **Persistent data**: named Docker volumes keep your config, repos, and logs across restarts.

## 📑 Table of Contents

- [🐳 Quick Start](#-quick-start)
- [🏗️ Architecture](#️-architecture)
- [🔑 Root user](#-root-user)
- [📋 Makefile Targets](#-makefile-targets)
- [⚙️ Environment Variables](#️-environment-variables)
- [🏃‍♂️ Runner Bootstrap](#️-runner-bootstrap)
- [💬 Contributing](#-contributing)
- [🛡️ License](#️-license)

---

## 🐳 Quick Start

**1️⃣ Map the hostname** (one time only). Add this line to `/etc/hosts`:

```text
127.0.0.1 gitlab.local
```

**2️⃣ Start everything:**

```sh
export GITLAB_ROOT_PASSWORD=<your-password>
make up
```

**3️⃣ Wait for GitLab to boot.** The first start takes a few minutes. Check progress with `make logs-gitlab`, and run `make health` to see when it is ready.

**4️⃣ Sign in** at <http://gitlab.local:8929> as `root` with the password you set. 🎉

| 🌐 Service | 🔗 Where |
| --- | --- |
| 🦊 GitLab web / API | <http://gitlab.local:8929> |
| 📦 Container registry | <http://gitlab.local:5050> |
| 🔐 Git over SSH | `localhost:2222` |
| 🏃 CI runner | Registered automatically, nothing to configure |

---

## 🏗️ Architecture

### 🗺️ High-level view

Everything runs on a single Docker host. The `make` targets drive Docker Compose, which creates three services on the `gitlab-local-net` bridge network, backed by named volumes.

```mermaid
%%{init: {"theme": "base", "themeVariables": {"fontSize": "15px", "lineColor": "#6b7280", "primaryTextColor": "#111827"}, "flowchart": {"curve": "basis"}}}%%
flowchart LR
    dev(["👩‍💻 <b>Developer</b><br/>browser · git · docker"]):::user
    make["🛠️ <b>Makefile</b><br/>make up · down · logs"]:::tool

    subgraph host["🖥️ DOCKER HOST"]
        direction LR
        compose["🐙 <b>Docker Compose</b><br/>src/docker-compose.yml"]:::tool

        subgraph net["🌐 gitlab-local-net (bridge)"]
            direction LR
            gitlab["🦊 <b>gitlab</b><br/>GitLab CE<br/>:8929 web · :5050 registry · :22 ssh"]:::gitlab
            init["📝 <b>gitlab-runner-init</b><br/>one-shot registration"]:::init
            runner["🏃 <b>gitlab-runner</b><br/>executes CI jobs"]:::runner
            jobs["⚙️ <b>CI job containers</b>"]:::jobs
        end

        sock{{"🔌 /var/run/docker.sock"}}:::sock

        subgraph vols["💾 NAMED VOLUMES"]
            direction TB
            v1[("gitlab_config")]:::vol
            v2[("gitlab_data")]:::vol
            v3[("gitlab_logs")]:::vol
            v4[("🔐 runner_bootstrap")]:::secret
            v5[("runner_config")]:::vol
        end
    end

    dev ==>|"make ..."| make ==> compose
    compose -.->|creates| net
    dev ==>|"HTTP 8929 · Registry 5050 · SSH 2222<br/>(127.0.0.1)"| gitlab

    gitlab --- v1 & v2 & v3
    gitlab ==>|"🌱 seeds bootstrap PAT"| v4
    init -->|"🔑 reads PAT"| v4
    init ==>|"REST API: create runner"| gitlab
    init -->|"writes config.toml"| v5
    runner --- v5
    runner ==>|"📡 polls for jobs"| gitlab
    runner ==>|"🚀 spawns"| sock
    sock ==> jobs
    jobs -.->|"clone / push images<br/>via gitlab.local alias"| gitlab

    classDef user fill:#fde68a,stroke:#d97706,stroke-width:3px,color:#451a03
    classDef tool fill:#e9d5ff,stroke:#7e22ce,stroke-width:2px,color:#3b0764
    classDef gitlab fill:#fed7aa,stroke:#ea580c,stroke-width:4px,color:#431407
    classDef init fill:#bfdbfe,stroke:#2563eb,stroke-width:2px,color:#172554
    classDef runner fill:#bbf7d0,stroke:#16a34a,stroke-width:3px,color:#052e16
    classDef jobs fill:#a7f3d0,stroke:#059669,stroke-width:2px,stroke-dasharray:5 3,color:#022c22
    classDef sock fill:#fecaca,stroke:#dc2626,stroke-width:2px,color:#450a0a
    classDef vol fill:#e0f2fe,stroke:#0284c7,stroke-width:2px,color:#082f49
    classDef secret fill:#fef08a,stroke:#ca8a04,stroke-width:3px,color:#422006

    style host fill:#f8fafc,stroke:#334155,stroke-width:3px,color:#0f172a
    style net fill:#fff7ed,stroke:#fb923c,stroke-width:2px,stroke-dasharray:6 4,color:#7c2d12
    style vols fill:#f0f9ff,stroke:#38bdf8,stroke-width:2px,stroke-dasharray:6 4,color:#0c4a6e
```

### 🔄 Startup sequence

What happens behind the scenes when you run `make up`:

```mermaid
%%{init: {"theme": "base", "themeVariables": {"actorBkg": "#fed7aa", "actorBorder": "#ea580c", "actorTextColor": "#431407", "signalColor": "#374151", "noteBkgColor": "#fef08a", "noteBorderColor": "#ca8a04", "noteTextColor": "#422006", "activationBkgColor": "#bbf7d0", "sequenceNumberColor": "#ffffff"}}}%%
sequenceDiagram
    autonumber
    actor U as 👩‍💻 You
    participant M as 🛠️ make
    participant G as 🦊 gitlab
    participant B as 🔐 runner_bootstrap
    participant I as 📝 runner-init
    participant R as 🏃 gitlab-runner

    rect rgb(237, 233, 254)
    Note over U,M: 🚀 Launch
    U->>M: make up
    M->>G: docker compose up -d
    Note over G: Container starts
    M->>I: start as soon as the gitlab container starts
    end

    rect rgb(255, 237, 213)
    Note over G,B: 🌱 GitLab bootstrap
    Note over G: Omnibus reconfigure runs
    G->>G: ensure_root_user.rb (create or restore root)
    G->>B: seed_token.rb writes limited-scope PAT
    end

    rect rgb(219, 234, 254)
    Note over I,G: 🔑 Runner registration
    I->>G: wait for REST API (up to WAIT_SECS)
    I->>B: wait for and read bootstrap PAT
    I->>G: create or reuse instance runner
    I->>R: write config.toml (shared runner_config volume)
    I-->>M: exit 0 (completed successfully)
    end

    rect rgb(220, 252, 231)
    Note over R,U: ✅ Ready
    M->>R: start gitlab-runner
    R->>G: poll for CI jobs
    U->>G: open http://gitlab.local:8929 🎉
    end
```

### 🧩 Components

| Component | Image | Role |
| --- | --- | --- |
| 🦊 `gitlab` | `gitlab/gitlab-ce` | GitLab web, API, SSH, and container registry |
| 📝 `gitlab-runner-init` | `gitlab/gitlab-runner` | One-shot job that registers the instance runner and writes its config |
| 🏃 `gitlab-runner` | `gitlab/gitlab-runner` | Long-running runner that launches CI jobs as Docker containers |

> ⚠️ **Security note:** CI jobs run on the `gitlab-local-net` bridge network (not the host network), but they can still reach services on the Docker host's bridge gateway. The runner also mounts the Docker socket. Do not run untrusted projects here without host firewall rules.

---

## 🔑 Root user

The `root` account is created automatically on the **first** database bootstrap using `GITLAB_ROOT_PASSWORD`. That environment variable only seeds the password during initial DB setup — it does not create or update the user on an existing database.

`src/runner/post-reconfigure.sh` now ensures the `root` user exists on every reconfigure before seeding the runner bootstrap token, so login works even if the database was initialized without a root account.

Default credentials (unless you override `GITLAB_ROOT_PASSWORD`):

- **Username:** `root`
- **Password:** `Kx9#mP2vL8nQ4wR7`

If login fails on an existing database, recreate the containers so the
reconfigure hook creates the root account. Volumes are preserved:

```sh
make down
make up
```

---

## 📋 Makefile Targets

| Target | Description |
| -------- | ------------- |
| `make up` | 🚀 Start GitLab and runner services in the background |
| `make down` | 🛑 Stop and remove containers |
| `make ps` | 📊 List running containers |
| `make logs` | 🪵 Follow all service logs |
| `make logs-gitlab` | 🪵 Follow GitLab container logs |
| `make logs-runner` | 🪵 Follow GitLab runner container logs |
| `make restart` | 🔄 Restart all services |
| `make build` | ⬇️ Pull and refresh prebuilt images |
| `make clean` | 🧹 Remove containers, volumes, and orphans |
| `make config` | 🔍 Validate and print the Compose configuration |
| `make status` | ✅ Show service and runner status |
| `make health` | ❤️ Check the GitLab health endpoint |
| `make shell` | 🐚 Open a shell in the GitLab container |
| `make runner-shell` | 🐚 Open a shell in the runner container |
| `make runner-status` | 🏃 Show runner container status |
| `make runner-verify` | ✅ Verify the GitLab runner |
| `make runner-register` | 📝 Register a new instance runner |
| `make runner-token` | 🔑 Re-seed the runner bootstrap token without restarting GitLab |
| `make stop` | ⏹️ Stop all services |
| `make start` | ▶️ Start all services |

---

## ⚙️ Environment Variables

| Variable | Default | Description |
| ---------- | --------- | ------------- |
| `GITLAB_ROOT_PASSWORD` | `Kx9#mP2vL8nQ4wR7` | Root password for GitLab |
| `GITLAB_EXTERNAL_URL` | `http://gitlab.local:8929` | External URL advertised for web/API |
| `REGISTRY_EXTERNAL_URL` | `http://gitlab.local:5050` | External URL advertised for the registry |
| `GITLAB_BIND_ADDR` | `127.0.0.1` | Host interface to publish ports on |

Set these in a `src/.env` file (git-ignored) or export them before running `make up`.

---

## 🏃‍♂️ Runner Bootstrap

CI jobs run on the `gitlab-local-net` bridge network. The runner registers automatically against GitLab using a limited-scope personal access token seeded on first reconfigure.

To re-seed an expired token without restarting GitLab:

```sh
make runner-token
make runner-register
```

### Runner scripts (`src/runner/`)

- `runner-init.sh` — Creates or reuses the instance runner through the GitLab REST API
- `post-reconfigure.sh` — Ensures root user exists, then seeds the bootstrap token into `/bootstrap` after reconfigure
- `seed_token.rb` — Creates a limited-scope PAT for runner bootstrap inside GitLab
- `ensure_root_user.rb` — Creates the root administrator (or restores admin status) with a unique email

---

## 💬 Contributing

We love contributions! Please review our [Contribution Guidelines](https://github.com/gvatsal60/gitlab-local/blob/HEAD/CONTRIBUTING.md) before submitting pull requests.

---

## 🛡️ License

This project is licensed under the **Apache License 2.0** — see the [LICENSE](https://github.com/gvatsal60/gitlab-local/blob/HEAD/LICENSE) file for details.

---

Made with ❤️ by [gvatsal60](https://github.com/gvatsal60)
