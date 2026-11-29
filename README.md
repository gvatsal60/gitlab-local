# 🚀 Project Template

[![License](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](https://img.shields.io/github/license/gvatsal60/project-template)
[![pre-commit.ci status](https://results.pre-commit.ci/badge/github/gvatsal60/project-template/master.svg)](https://results.pre-commit.ci/latest/github/gvatsal60/project-template/HEAD)
[![Codacy Badge](https://app.codacy.com/project/badge/Grade/7ae60c7a6c824bfea751067f08618c0d)](https://app.codacy.com/gh/gvatsal60/project-template/dashboard?utm_source=gh&utm_medium=referral&utm_content=&utm_campaign=Badge_grade)
[![CodeFactor](https://www.codefactor.io/repository/github/gvatsal60/project-template/badge)](https://www.codefactor.io/repository/github/gvatsal60/project-template)
![GitHub pull-requests](https://img.shields.io/github/issues-pr/gvatsal60/project-template)
![GitHub Issues](https://img.shields.io/github/issues/gvatsal60/project-template)
![GitHub forks](https://img.shields.io/github/forks/gvatsal60/project-template)
![GitHub stars](https://img.shields.io/github/stars/gvatsal60/project-template)

Welcome to the `Project Template` repository! This serves as your starting point for new projects,
packed with the essential tools to ensure smooth development, code quality, and consistent documentation.
Inside, you'll find:

1. 📄 README.md
2. 📝 LICENSE
3. 🚫 .gitignore
4. 🧑‍🤝‍🧑 CODE_OF_CONDUCT.md
5. ✍️ CONTRIBUTING.md
6. 💰 FUNDING.yml
7. 📜 CHANGELOG.md

## 🛠️ Installation

To set up your project using this template, just follow these simple steps:

1. **Clone the repository:**

   ```sh
   git clone https://github.com/gvatsal60/project-template.git
   cd project-template
   ```

2. **Customize According to Your Project:**
   * 🎯 Replace `[Project Name]`
   * 📧 Update `[contact email]`
   * 💡 Follow `[coding style guide]`

## 🐳 Running GitLab Locally

This project includes a Docker Compose setup (`src/docker-compose.yml`) for running GitLab CE with an
auto-configured GitLab Runner locally. Manage it with the Makefile targets below.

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

GitLab is available at <http://gitlab.local:8929>. Add this to `/etc/hosts` once:

```
127.0.0.1 gitlab.local
```

The container registry is available at <http://gitlab.local:5050>.

### Environment variables

| Variable | Default | Description |
| ---------- | --------- | ------------- |
| `GITLAB_ROOT_PASSWORD` | `rootroot` | Root password for GitLab |
| `GITLAB_EXTERNAL_URL` | `http://gitlab.local:8929` | External URL advertised for web/API |
| `REGISTRY_EXTERNAL_URL` | `http://gitlab.local:5050` | External URL advertised for the registry |
| `GITLAB_BIND_ADDR` | `127.0.0.1` | Host interface to publish ports on |

For HTTPS, terminate TLS in a reverse proxy in front of ports 8929/5050 and set the
`*_EXTERNAL_URL` variables to the `https://` hostnames. GitLab itself listens on plain HTTP.

## 💬 Contributing

We love contributions! If you'd like to help improve this project, please review our
[Contribution Guidelines](https://github.com/gvatsal60/project-template/blob/HEAD/CONTRIBUTING.md)
before submitting pull requests.

## 🛡️ License

This project is licensed under the Apache License 2.0 License -
see the [LICENSE](https://github.com/gvatsal60/project-template/blob/HEAD/LICENSE)
file for details.
