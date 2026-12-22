class Ephedrine < Formula
  desc "Keep your Mac awake while coding agents work, then let it sleep"
  homepage "https://github.com/3xyy/ephedrine"
  url "https://github.com/3xyy/ephedrine/archive/refs/tags/v1.3.7.tar.gz"
  sha256 "22f3ec3e781996c0f9bcb8ca4e1bd5ce8bbab4ce9a063f658d9229048b6fd9f8"
  license "MIT"
  head "https://github.com/3xyy/ephedrine.git", branch: "main"

  depends_on macos: :sonoma

  def install
    # Ad-hoc signed: built on your Mac, so Gatekeeper never quarantines it.
    ENV["CODESIGN_IDENTITY"] = "-"
    system "scripts/bundle.sh", prefix
    libexec.install "scripts/hook.sh", "scripts/install_hooks.py", "scripts/opencode-plugin.js"
    bin.install "scripts/ephedrine"
  end

  def caveats
    <<~EOS
      To finish, run:
        ephedrine setup
      It puts Ephedrine in ~/Applications, adds its hooks to Claude Code
      (~/.claude/settings.json), and to Codex and OpenCode if you have them,
      and starts it. Run it again after upgrading.
    EOS
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/ephedrine version").strip
    assert_path_exists prefix/"Ephedrine.app/Contents/MacOS/Ephedrine"
    # What `ephedrine setup` adds to a Claude Code settings file.
    settings = testpath/"settings.json"
    settings.write "{}"
    hook = "/x/.claude/ephedrine/hook.sh"
    system "/usr/bin/python3", libexec/"install_hooks.py", "claude", "add", settings, hook
    assert_match "UserPromptSubmit", settings.read
  end
end
