# frozen_string_literal: true

# Ensures the root administrator account exists before runner bootstrap
# token seeding. Runs inside the GitLab container via gitlab-rails runner
# (see src/runner/post-reconfigure.sh).
#
# - Creates root if missing, with a unique email to avoid uniqueness conflicts
# - Restores admin=true on an existing root user that lost admin privileges
# - Exits non-zero on failure so the caller can retry

user = User.find_by(username: 'root')
if user.nil?
  email = "root+#{Time.now.to_i}@gitlab.local"
  user = User.new(
    username: 'root',
    name: 'Administrator',
    email: email,
    password: ENV['GITLAB_ROOT_PASSWORD'],
    password_confirmation: ENV['GITLAB_ROOT_PASSWORD'],
    admin: true
  )
  user.skip_confirmation!
  user.save!
  puts 'root user created'
else
  unless user.admin?
    user.admin = true
    user.save!
    puts 'root admin restored'
  end
  puts 'root user already exists'
end
