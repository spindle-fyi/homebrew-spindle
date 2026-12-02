# Spindle's Homebrew formula. The engine is a native binary
# (libexec/engine), so no Python and no uv are needed.
class Spindle < Formula
  desc "Search everything on your Mac, for you and your AI apps"
  homepage "https://spindle.fyi"
  url "https://downloads.spindle.fyi/103207472025ccc21d73fe7768e2457a/spindle-0.2.0.tar.gz"
  version "0.2.0"
  sha256 "49ab79ebb8378a0f8e1515b35cdcc73d8c1f8adbfdb91299f137a477e4b264d0"
  revision 3

  depends_on :macos
  depends_on arch: :arm64 # the engine is built for one architecture

  # the engine's bundled libraries are signed and linked as built: nothing
  # of Homebrew's cleanup touches them
  skip_clean "libexec/engine"

  def install
    libexec.install "engine", "Spindle.app", "Spindle Search.app", "extension"
    runtime = File.read("spindle-runtime")
      .gsub("@LIBEXEC@", "\"#{opt_libexec}\"")
      .gsub("@BUILD@", "0.2.0-6f6d7d3de3")
    (libexec/"spindle-runtime").write runtime
    chmod 0755, libexec/"spindle-runtime"
    bin.install_symlink libexec/"spindle-runtime" => "spindle"
  end

  # Spindle starts through its own launchd agent (`spindle install`), not
  # this: it's kept for anyone who chooses brew services. Once Spindle is
  # installed, `spindle restart` moves it off brew services onto its own
  # agent.
  service do
    run [opt_libexec/"Spindle.app/Contents/MacOS/Spindle", opt_libexec/"spindle-runtime", "serve"]
    keep_alive true
    log_path var/"log/spindle.log"
    error_log_path var/"log/spindle.log"
    environment_variables PATH: std_service_path_env
  end

  def caveats
    <<~EOS
      First, `which spindle` should print #{HOMEBREW_PREFIX}/bin/spindle. If it
      prints another (an older Spindle), remove that one (for ~/.local/bin/spindle,
      from uv: uv tool uninstall spindle) and open a new terminal window.

      Set up the Spindle app (once): it starts now and at each login,
      readies the Spindle extension's files for Chrome, and downloads the
      search models:
        spindle install
      Then open it in your browser and choose what to search:
        spindle ui
      Or in its own window, with a menu-bar item (Control-Option-Space searches):
        cp -R "#{opt_libexec}/Spindle Search.app" ~/Applications/

      Safari, Notes, Messages and Mail need Full Disk Access for "Spindle":
      the Sources screen has a button to that setting.

      After brew upgrade spindle, restart the Spindle app to run the new version
      (this also updates the Spindle extension's files; then reload it in
      chrome://extensions):
        spindle restart
      (until releases are signed with a Developer ID, turn Full Disk Access
      for Spindle off and on again after each upgrade.)

      To remove it: spindle uninstall (add --data to delete what it indexed),
      then brew uninstall spindle.
    EOS
  end

  test do
    assert_match "Spindle", shell_output("#{bin}/spindle --help")
  end
end
