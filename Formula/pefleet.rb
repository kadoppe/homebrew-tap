# packaging/formula.sh in the repository of pefleet fills in the version and the checksums of a release.
class Pefleet < Formula
  desc "Drive parallel coding agents from a queue of goals"
  homepage "https://github.com/kadoppe/pefleet"
  version "0.26.0"
  license "MIT"

  on_macos do
    # Stops `brew install --force` on an Intel Mac, which ignores disable!
    depends_on arch: :arm64

    on_arm do
      url "https://github.com/kadoppe/pefleet/releases/download/v#{version}/pefleet-#{version}-aarch64-apple-darwin.tar.gz"
      sha256 "897f9f3b81adb798b50b166a42192d731777cf27f29f29e5849bec480c1be5e2"
    end
    on_intel do
      # There is no archive for Intel Macs. This is the one for the others, because Homebrew cannot read a formula
      # that has no url.
      url "https://github.com/kadoppe/pefleet/releases/download/v#{version}/pefleet-#{version}-aarch64-apple-darwin.tar.gz"
      sha256 "897f9f3b81adb798b50b166a42192d731777cf27f29f29e5849bec480c1be5e2"
      # Ends the installation before any download. `brew upgrade` skips a disabled formula.
      disable! date:    "2026-12-13",
               because: "has no archive for Intel Macs after 0.6.0 (how to build it: https://github.com/kadoppe/pefleet#install)"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/kadoppe/pefleet/releases/download/v#{version}/pefleet-#{version}-aarch64-unknown-linux-musl.tar.gz"
      sha256 "c62d2e49ef5eb933ad49abe018bebcdd5fe3546b7aefa70483d4c0abe5021f3b"
    end
    on_intel do
      url "https://github.com/kadoppe/pefleet/releases/download/v#{version}/pefleet-#{version}-x86_64-unknown-linux-musl.tar.gz"
      sha256 "4bf6c09275731256393e8b7a4aa18c6ee43e7a197489c8f9c92e7bcd771c33ad"
    end
  end

  def install
    # pefleet looks for its files next to the executable, after links.
    libexec.install "pefleet", "extensions", "pipelines", "prompts"
    bin.install_symlink libexec/"pefleet"
  end

  test do
    assert_equal "pefleet #{version}", shell_output("#{bin}/pefleet --version").strip
    system bin/"pefleet", "init"
    # `check` finds the prompts and checks of the pipeline only if the files are in their place.
    system bin/"pefleet", "add", "hello", "Say hello", "--pipeline", "quick-pr"
    assert_match(/\AOK: /, shell_output("#{bin}/pefleet check"))
  end
end
