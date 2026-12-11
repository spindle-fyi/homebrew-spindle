# Spindle's Homebrew formula. The engine is a native binary
# (libexec/engine.tar.gz, unpacked by spindle-runtime), so no Python and no
# uv are needed.
class Spindle < Formula
  desc "Search everything on your Mac, for you and your AI apps"
  homepage "https://spindle.fyi"
  url "https://downloads.spindle.fyi/22fc7962fada78831506ada11a935acf/spindle-0.2.3.tar.gz"
  version "0.2.3"
  sha256 "f92953dab871f34cebad29b1a809d3ffe0bf234645e67e4e3e3afd4eb725b8c7"
  revision 1

  depends_on macos: :sonoma # the oldest macOS it's built and tested for
  depends_on arch: :arm64 # the engine is built for one architecture

  def install
    # the engine is one archive (spindle-runtime unpacks it into its cache):
    # Homebrew relinks and re-signs ad hoc any library it finds in the keg,
    # which would undo the engine's Developer ID signature
    libexec.install "engine.tar.gz", "Spindle.app", "extension"
    runtime = File.read("spindle-runtime")
      .gsub("@LIBEXEC@", "\"#{opt_libexec}\"")
      .gsub("@BUILD@", "0.2.3-a025b36dae")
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

      Set up the Spindle app (once): it puts Spindle in your Applications
      folder and opens it, starts it now and at each login, readies the
      Spindle extension's files for Chrome, and downloads the search models:
        spindle install
      Then choose what to search in Spindle's window. Control-Option-Space
      searches from anywhere; its menu-bar item opens it too.

      Notes, Messages, Mail, Safari and Podcasts need Full Disk Access for "Spindle":
      the Sources screen has a button to that setting.

      After brew upgrade spindle, restart the Spindle app to run the new version
      (this also updates Spindle in your Applications folder and the Spindle
      extension's files; then reload it in chrome://extensions):
        spindle restart
      (Updating from an unsigned release, before 0.2.3_1: turn Full Disk
      Access for Spindle off and on again once; from then on upgrades keep
      it. From a release with Spindle Search: remove the Spindle listed
      there, then add the one in your Applications folder.)

      To remove it: spindle uninstall (add --data to delete what it indexed),
      then brew uninstall spindle.
    EOS
  end

  test do
    assert_match "Spindle", shell_output("#{bin}/spindle --help")
  end
end
