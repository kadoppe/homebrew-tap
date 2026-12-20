# packaging/formula.sh in the repository of pefleet fills in the version and the checksums of a release.
class Pefleet < Formula
  desc "Drive parallel coding agents from a queue of goals"
  homepage "https://github.com/kadoppe/pefleet"
  version "0.18.0"
  license "MIT"

  on_macos do
    # Stops `brew install --force` on an Intel Mac, which ignores disable!
    depends_on arch: :arm64

    on_arm do
      url "https://github.com/kadoppe/pefleet/releases/download/v#{version}/pefleet-#{version}-aarch64-apple-darwin.tar.gz"
      sha256 "a29c89df311caf49f2d6a9d479c133f6daf03b5bcbe68483c271414c4f74abaa"
    end
    on_intel do
      # There is no archive for Intel Macs. This is the one for the others, because Homebrew cannot read a formula
      # that has no url.
      url "https://github.com/kadoppe/pefleet/releases/download/v#{version}/pefleet-#{version}-aarch64-apple-darwin.tar.gz"
      sha256 "a29c89df311caf49f2d6a9d479c133f6daf03b5bcbe68483c271414c4f74abaa"
      # Ends the installation before any download. `brew upgrade` skips a disabled formula.
      disable! date:    "2026-12-13",
               because: "has no archive for Intel Macs after 0.6.0 (how to build it: https://github.com/kadoppe/pefleet#install)"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/kadoppe/pefleet/releases/download/v#{version}/pefleet-#{version}-aarch64-unknown-linux-musl.tar.gz"
      sha256 "c1342f928e82eb479dbcb728664ae6990785f1f3d7bc95a56bcddfe56701c10f"
    end
    on_intel do
      url "https://github.com/kadoppe/pefleet/releases/download/v#{version}/pefleet-#{version}-x86_64-unknown-linux-musl.tar.gz"
      sha256 "ecd71f17e5b809a3858219b07e1964a02989c1122859ae754c0a54d3afead9e0"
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
