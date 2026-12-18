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

def write_json_atomic(path, original, data)
  updated = JSON.pretty_generate(data) + "\n"
  return if updated == original

  Tempfile.create(".release-pins", File.dirname(path)) do |file|
    file.write(updated)
    file.chmod(File.stat(path).mode & 0o777)
    file.close
    File.rename(file.path, path)
  end
end

def refresh_epic_pin(path)
  original = File.read(path)
  pin = JSON.parse(original)
  headers = IO.popen(
    ["curl", "--fail", "--silent", "--show-error", "--head", "--retry", "2", "--max-time", "30",
     "https://launcher-public-service-prod06.ol.epicgames.com/launcher/api/installer/download/EpicGamesLauncher-x86_64.deb"], &:read
  )
  raise "Could not check Epic Games Launcher release" unless $?.success?

  location = headers.lines.find { |line| line.match?(/\Alocation:/i) }
  encoded = location&.match(%r{/Builds/EGLv2/([^/]+)/Linux/})&.[](1)
  latest = encoded&.gsub(/%2[bB]/, "+")
  unless latest&.match?(/\A\d+\.\d+\.\d+\+g[[:xdigit:]]+\z/)
    raise "invalid version in Epic's redirect: #{latest}"
  end

  if latest == pin.fetch("version")
    puts "epic-games-launcher: #{latest}"
    return
  end

  url = "https://content-download-egs.distro.on.epicgames.com/Builds/EGLv2/#{encoded}/Linux/EpicGamesLauncher-x86_64.deb"
  prefetch = IO.popen(["nix", "store", "prefetch-file", "--json", url], &:read)
  raise "Could not prefetch Epic Games Launcher #{latest}" unless $?.success?

  hash = JSON.parse(prefetch).fetch("hash")
  raise "invalid hash for #{latest}: #{hash}" unless hash.match?(/\Asha256-[A-Za-z0-9+\/=]+\z/)

  pin["version"] = latest
  pin["hash"] = hash
  write_json_atomic(path, original, pin)
  puts "epic-games-launcher: #{latest}"
end

def refresh_pins(path)
  return refresh_epic_pin(path) if File.basename(path) == "epic-games-release.json"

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

  write_json_atomic(path, original, pins)
  pins.each { |name, pin| puts "#{name}: #{pin.fetch("tag")}" }
end

paths = ARGV.empty? ? %w[modules/system/minecraft-releases.json modules/system/epic-games-release.json] : ARGV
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
