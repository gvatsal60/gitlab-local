# 🐙 GitLab Local

[![License: Apache-2.0](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](https://github.com/gvatsal60/gitlab-local/blob/master/LICENSE)
[![GitHub pull-requests](https://img.shields.io/github/issues-pr/gvatsal60/gitlab-local.svg)](https://github.com/gvatsal60/gitlab-local/pulls)
[![GitHub Issues](https://img.shields.io/github/issues/gvatsal60/gitlab-local.svg)](https://github.com/gvatsal60/gitlab-local/issues)
[![GitHub forks](https://img.shields.io/github/forks/gvatsal60/gitlab-local.svg)](https://github.com/gvatsal60/gitlab-local/network/members)
[![GitHub stars](https://img.shields.io/github/stars/gvatsal60/gitlab-local.svg)](https://github.com/gvatsal60/gitlab-local/stargazers)

Run **GitLab CE** with an **auto-configured GitLab Runner** locally via **Docker Compose**, managed entirely from the **Makefile**.

---

## 🐳 Quick Start

```sh
export GITLAB_ROOT_PASSWORD=<your-password>
make up
```

🎉 GitLab is available at <http://gitlab.local:8929>.
🔑 Log in as `root` with the password you set.
📦 Container registry is at <http://gitlab.local:5050>.

Add this to `/etc/hosts` on your machine:

```text
127.0.0.1 gitlab.local
```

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

## 🔁 GitHub Actions Workflows

| Workflow                            | Trigger                                        | Description                                            |
|-------------------------------------|------------------------------------------------|--------------------------------------------------------|
| `.github/workflows/bot-pr.yaml`     | `pull_request`, `push` (master/main)           | Triggers bot merge via reusable workflow               |
| `.github/workflows/trivy-scan.yaml` | `pull_request`, `push` (master/main)           | Trivy container image vulnerability scan               |

---

## 💬 Contributing

We love contributions! Please review our [Contribution Guidelines](https://github.com/gvatsal60/gitlab-local/blob/HEAD/CONTRIBUTING.md) before submitting pull requests.

---

## 🛡️ License

This project is licensed under the **Apache License 2.0** — see the [LICENSE](https://github.com/gvatsal60/gitlab-local/blob/HEAD/LICENSE) file for details.

---

Made with ❤️ by [gvatsal60](https://github.com/gvatsal60)
