#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

ruby -rjson -rtempfile - "$@" <<'RUBY'
def github_release_json(repo, endpoint)
  response = IO.popen(
    ["curl", "--fail", "--silent", "--show-error", "--retry", "2", "--max-time", "30",
     "https://api.github.com/repos/#{repo}/releases#{endpoint}"], &:read
  )
  raise "Could not check releases for #{repo}" unless $?.success?
  JSON.parse(response)
end

def stable_release(pin)
  repo = pin.fetch("repo")
  return github_release_json(repo, "/latest") unless horizon?(pin)

  # Horizon publishes game and launcher releases together.
  (1..).each do |page|
    releases = github_release_json(repo, "?per_page=100&page=#{page}")
    break if releases.empty?
    release = releases.find do |entry|
      !entry.fetch("prerelease") && !entry.fetch("draft") &&
        entry.fetch("tag_name").match?(/\Alauncher@\d+\.\d+\.\d+\z/)
    end
    return release if release
  end
  raise "Could not find a stable launcher release for #{repo}"
end

def horizon?(pin)
  pin.fetch("repo") == "horizon-rust/horizon"
end

def refresh_pins(path)
  original = File.read(path)
  pins = JSON.parse(original)
  pins.each do |name, pin|
    release = stable_release(pin)
    tag = release.fetch("tag_name")
    asset = release.fetch("assets").find { |entry| entry.fetch("name") == pin.fetch("asset") }
    digest = asset&.fetch("digest", nil)
    valid_tag = horizon?(pin) ? /\Alauncher@\d+\.\d+\.\d+\z/ : /\Av\d+\.\d+\.\d+\z/
    unless tag.match?(valid_tag) && digest&.match?(/\Asha256:[0-9a-f]{64}\z/)
      raise "#{name} #{tag} has no verified SHA-256 for #{pin.fetch("asset")}"
    end
    pin["tag"] = tag
    pin["sha256"] = digest.delete_prefix("sha256:")
  end

  updated = JSON.pretty_generate(pins) + "\n"
  if updated != original
    Tempfile.create(".release-pins", File.dirname(path)) do |file|
      file.write(updated)
      file.chmod(File.stat(path).mode & 0o777)
      file.close
      File.rename(file.path, path)
    end
  end
  pins.each { |name, pin| puts "#{name}: #{pin.fetch("tag")}" }
end

paths = ARGV.empty? ? %w[modules/system/minecraft-releases.json modules/system/chat-on-steroids-release.json] : ARGV
failed = false
paths.each do |path|
  begin
    refresh_pins(path)
  rescue StandardError => error
    warn "#{path}: #{error.message}. Keeping previous release pins."
    failed = true
  end
end
exit 1 if failed
RUBY
