#!/bin/sh
# Runs inside the GitLab container after `gitlab-ctl reconfigure`
# (GITLAB_POST_RECONFIGURE_SCRIPT). Never fails the container: errors are logged
# and gitlab-runner-init will time out with a clear message instead.

mkdir -p /bootstrap
chown git:git /bootstrap
chmod 700 /bootstrap

# Ensure the root user exists before seeding the bootstrap token.
# GITLAB_ROOT_PASSWORD only seeds the password on initial DB bootstrap;
# on an existing database no user would exist and login would fail.
echo "Ensuring root user exists..."
if ! gitlab-rails runner -e production "
    u = User.find_by(username: 'root')
    if u.nil?
        u = User.new(username: 'root', name: 'Administrator',
                    email: 'admin@example.com',
                    password: ENV['GITLAB_ROOT_PASSWORD'],
                    password_confirmation: ENV['GITLAB_ROOT_PASSWORD'],
                    admin: true)
        u.skip_confirmation!
        u.save!
        puts 'root user created'
    else
        puts 'root user already exists'
    end
"; then
    echo "WARNING: could not ensure root user"
fi
echo "Seeding runner bootstrap token..."
if ! gitlab-rails runner /opt/runner/seed_token.rb; then
    echo "WARNING: failed to seed runner bootstrap token"
fi
exit 0
