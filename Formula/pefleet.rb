# packaging/formula.sh in the repository of pefleet fills in the version and the checksums of a release.
class Pefleet < Formula
  desc "Drive parallel coding agents from a queue of goals"
  homepage "https://github.com/kadoppe/pefleet"
  version "0.11.0"
  license "MIT"

  # The extensions need it. macOS has had one since Sequoia.
  uses_from_macos "jq", since: :sequoia

  on_macos do
    # Stops `brew install --force` on an Intel Mac, which ignores disable!
    depends_on arch: :arm64

    on_arm do
      url "https://github.com/kadoppe/pefleet/releases/download/v#{version}/pefleet-#{version}-aarch64-apple-darwin.tar.gz"
      sha256 "d3dabceaec0786b193011d92e14d680643dccdc7eba4d972c166765c82862131"
    end
    on_intel do
      # There is no archive for Intel Macs. This is the one for the others, because Homebrew cannot read a formula
      # that has no url.
      url "https://github.com/kadoppe/pefleet/releases/download/v#{version}/pefleet-#{version}-aarch64-apple-darwin.tar.gz"
      sha256 "d3dabceaec0786b193011d92e14d680643dccdc7eba4d972c166765c82862131"
      # Ends the installation before any download. `brew upgrade` skips a disabled formula.
      disable! date:    "2026-12-13",
               because: "has no archive for Intel Macs after 0.6.0 (how to build it: https://github.com/kadoppe/pefleet#install)"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/kadoppe/pefleet/releases/download/v#{version}/pefleet-#{version}-aarch64-unknown-linux-musl.tar.gz"
      sha256 "288e30a6efb63c9f77dd9f0e166fe894917d2481b6a1dad2805e716a8c546410"
    end
    on_intel do
      url "https://github.com/kadoppe/pefleet/releases/download/v#{version}/pefleet-#{version}-x86_64-unknown-linux-musl.tar.gz"
      sha256 "1c3a8ebb370c3a71aae58c951a6eaea79ba0d006039ef274e163bfb1ca2a85d0"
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
