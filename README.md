# 🚀 Project Template

[![License](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](https://img.shields.io/github/license/gvatsal60/gitlab-local)
[![pre-commit.ci status](https://results.pre-commit.ci/badge/github/gvatsal60/gitlab-local/master.svg)](https://results.pre-commit.ci/latest/github/gvatsal60/gitlab-local/HEAD)
[![Codacy Badge](https://app.codacy.com/project/badge/Grade/7ae60c7a6c824bfea751067f08618c0d)](https://app.codacy.com/gh/gvatsal60/gitlab-local/dashboard?utm_source=gh&utm_medium=referral&utm_content=&utm_campaign=Badge_grade)
[![CodeFactor](https://www.codefactor.io/repository/github/gvatsal60/gitlab-local/badge)](https://www.codefactor.io/repository/github/gvatsal60/gitlab-local)
![GitHub pull-requests](https://img.shields.io/github/issues-pr/gvatsal60/gitlab-local)
![GitHub Issues](https://img.shields.io/github/issues/gvatsal60/gitlab-local)
![GitHub forks](https://img.shields.io/github/forks/gvatsal60/gitlab-local)
![GitHub stars](https://img.shields.io/github/stars/gvatsal60/gitlab-local)

# GitLab Local

Run GitLab CE with an auto-configured GitLab Runner locally via Docker Compose, managed entirely from the Makefile.

## 🐳 Quick Start

```sh
export GITLAB_ROOT_PASSWORD=<your-password>
make up
```

GitLab is available at <http://gitlab.local:8929>. Log in as `root` with the password you set.
The container registry is available at <http://gitlab.local:5050>.

Add this to `/etc/hosts` on your machine:

```
127.0.0.1 gitlab.local
```

### Makefile targets

| Target | Description |
| -------- | ------------- |
| `make up` | Start GitLab and runner services in the background |
| `make down` | Stop and remove containers |
| `make ps` | List running containers |
| `make logs` | Follow all service logs |
| `make logs-gitlab` | Follow GitLab container logs |
| `make logs-runner` | Follow GitLab runner container logs |
| `make restart` | Restart all services |
| `make build` | Pull and refresh prebuilt images |
| `make clean` | Remove containers, volumes, and orphans |
| `make config` | Validate and print the Compose configuration |
| `make status` | Show service and runner status |
| `make health` | Check the GitLab health endpoint |
| `make shell` | Open a shell in the GitLab container |
| `make runner-shell` | Open a shell in the runner container |
| `make runner-status` | Show runner container status |
| `make runner-verify` | Verify the GitLab runner |
| `make runner-register` | Register a new instance runner |
| `make runner-token` | Re-seed the runner bootstrap token without restarting GitLab |
| `make stop` | Stop all services |
| `make start` | Start all services |

### Environment variables

| Variable | Default | Description |
| ---------- | --------- | ------------- |
| `GITLAB_ROOT_PASSWORD` | `rootroot` | Root password for GitLab |
| `GITLAB_EXTERNAL_URL` | `http://gitlab.local:8929` | External URL advertised for web/API |
| `REGISTRY_EXTERNAL_URL` | `http://gitlab.local:5050` | External URL advertised for the registry |
| `GITLAB_BIND_ADDR` | `127.0.0.1` | Host interface to publish ports on |

Set these in a `src/.env` file (git-ignored) or export them before running `make up`.

## 🐳 Running GitLab CE with GitLab Runner Locally

This project provides a Docker Compose setup (`src/docker-compose.yml`) for running GitLab CE with an
auto-configured GitLab Runner locally. Manage it entirely from the Makefile.

### Prerequisites

* Docker and Docker Compose
* Add this to `/etc/hosts` on your machine:

  ```
  127.0.0.1 gitlab.local
  ```

### Makefile targets

| Target | Description |
| -------- | ------------- |
| `make up` | Start GitLab and runner services in the background |
| `make down` | Stop and remove containers |
| `make ps` | List running containers |
| `make logs` | Follow all service logs |
| `make logs-gitlab` | Follow GitLab container logs |
| `make logs-runner` | Follow GitLab runner container logs |
| `make restart` | Restart all services |
| `make build` | Pull and refresh prebuilt images |
| `make clean` | Remove containers, volumes, and orphans |
| `make config` | Validate and print the Compose configuration |
| `make status` | Show service and runner status |
| `make health` | Check the GitLab health endpoint |
| `make shell` | Open a shell in the GitLab container |
| `make runner-shell` | Open a shell in the runner container |
| `make runner-status` | Show runner container status |
| `make runner-verify` | Verify the GitLab runner |
| `make runner-register` | Register a new instance runner |
| `make runner-token` | Re-seed the runner bootstrap token without restarting GitLab |
| `make stop` | Stop all services |
| `make start` | Start all services |

### Quick start

```sh
export GITLAB_ROOT_PASSWORD=<your-password>
make up
```

GitLab is available at <http://gitlab.local:8929>. Log in as `root` with the password you set.
The container registry is available at <http://gitlab.local:5050>.

### Environment variables

| Variable | Default | Description |
| ---------- | --------- | ------------- |
| `GITLAB_ROOT_PASSWORD` | `rootroot` | Root password for GitLab |
| `GITLAB_EXTERNAL_URL` | `http://gitlab.local:8929` | External URL advertised for web/API |
| `REGISTRY_EXTERNAL_URL` | `http://gitlab.local:5050` | External URL advertised for the registry |
| `GITLAB_BIND_ADDR` | `127.0.0.1` | Host interface to publish ports on |

Set these in a `src/.env` file (git-ignored) or export them before running `make up`.

### Runner bootstrap

CI jobs run on the `gitlab-local-net` bridge network. The runner registers automatically
against GitLab using a limited-scope personal access token seeded on first reconfigure.
To re-seed an expired token without restarting GitLab:

```sh
make runner-token
make runner-register
```

### Runner scripts

The runner bootstrap logic lives in `src/runner/`:

* `runner-init.sh` — Creates or reuses the instance runner through the GitLab REST API
* `post-reconfigure.sh` — Seeds the bootstrap token into `/bootstrap` after reconfigure
* `seed_token.rb` — Creates a limited-scope PAT for runner bootstrap inside GitLab

## 🧩 Devcontainer

A VS Code DevContainer is provided in `.devcontainer/`. On creation, `postCreateScript.sh`
installs Linux aliases for a consistent shell experience.

Recommended VS Code extensions (auto-installed):

* markdownlint, EditorConfig, shell-format, shellcheck, bash debugging tools
* Docker, Prettier, Code Spell Checker, Error Lens

## 🔍 Pre-commit hooks

A comprehensive `.pre-commit-config.yaml` runs on every commit, including:

* General checks (YAML, JSON, symlinks, secrets, trailing whitespace, etc.)
* Shell: shfmt, shellcheck, bashate
* Python: ruff, mypy, flake8, isort, pyupgrade, autopep8
* Web: ESLint, JSHint, CSSLint, SCSS lint
* Makefiles: checkmake
* Terraform: tf-fmt, tf-validate
* Secrets: gitleaks, talisman
* Markdown: markdownlint-cli2

Install pre-commit:

```sh
pre-commit install
```

## 🔁 GitHub Actions workflows

| Workflow | Trigger | Description |
|----------|---------|-------------|
| `.github/workflows/bot-pr.yaml` | `pull_request` | Triggers bot merge via reusable workflow |
| `.github/workflows/trivy-scan.yaml` | `pull_request`, `push` (master/main) | Trivy container image vulnerability scan |

## 💬 Contributing

We love contributions! If you'd like to help improve this project, please review our
[Contribution Guidelines](https://github.com/gvatsal60/gitlab-local/blob/HEAD/CONTRIBUTING.md)
before submitting pull requests.

## 🛡️ License

This project is licensed under the Apache License 2.0 License -
see the [LICENSE](https://github.com/gvatsal60/gitlab-local/blob/HEAD/LICENSE)
file for details.
