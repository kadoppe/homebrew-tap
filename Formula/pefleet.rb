# packaging/formula.sh in the repository of pefleet fills in the version and the checksums of a release.
class Pefleet < Formula
  desc "Drive parallel coding agents from a queue of goals"
  homepage "https://github.com/kadoppe/pefleet"
  version "0.16.0"
  license "MIT"

  # The extensions need it. macOS has had one since Sequoia.
  uses_from_macos "jq", since: :sequoia

  on_macos do
    # Stops `brew install --force` on an Intel Mac, which ignores disable!
    depends_on arch: :arm64

    on_arm do
      url "https://github.com/kadoppe/pefleet/releases/download/v#{version}/pefleet-#{version}-aarch64-apple-darwin.tar.gz"
      sha256 "8f9f51ab624473bd4e8b81c3f6d59904f35e1c185e49f9a0dfe18cb3bc470c99"
    end
    on_intel do
      # There is no archive for Intel Macs. This is the one for the others, because Homebrew cannot read a formula
      # that has no url.
      url "https://github.com/kadoppe/pefleet/releases/download/v#{version}/pefleet-#{version}-aarch64-apple-darwin.tar.gz"
      sha256 "8f9f51ab624473bd4e8b81c3f6d59904f35e1c185e49f9a0dfe18cb3bc470c99"
      # Ends the installation before any download. `brew upgrade` skips a disabled formula.
      disable! date:    "2026-12-13",
               because: "has no archive for Intel Macs after 0.6.0 (how to build it: https://github.com/kadoppe/pefleet#install)"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/kadoppe/pefleet/releases/download/v#{version}/pefleet-#{version}-aarch64-unknown-linux-musl.tar.gz"
      sha256 "9c2cabe93b91fc8b43d628e3883123b56bd6c40e5efb0187412c28554faff8e0"
    end
    on_intel do
      url "https://github.com/kadoppe/pefleet/releases/download/v#{version}/pefleet-#{version}-x86_64-unknown-linux-musl.tar.gz"
      sha256 "0dd4f4ca687dfc176e5a59ea0d78453f17599fbee4f1af6c4576536040fc2f46"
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
