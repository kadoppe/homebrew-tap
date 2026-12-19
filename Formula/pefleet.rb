# packaging/formula.sh in the repository of pefleet fills in the version and the checksums of a release.
class Pefleet < Formula
  desc "Drive parallel coding agents from a queue of goals"
  homepage "https://github.com/kadoppe/pefleet"
  version "0.17.0"
  license "MIT"

  on_macos do
    # Stops `brew install --force` on an Intel Mac, which ignores disable!
    depends_on arch: :arm64

    on_arm do
      url "https://github.com/kadoppe/pefleet/releases/download/v#{version}/pefleet-#{version}-aarch64-apple-darwin.tar.gz"
      sha256 "d5569f2638f841439ce694f1a9b084b9ed07b43db328b0dcdf2d79cd6b9e727f"
    end
    on_intel do
      # There is no archive for Intel Macs. This is the one for the others, because Homebrew cannot read a formula
      # that has no url.
      url "https://github.com/kadoppe/pefleet/releases/download/v#{version}/pefleet-#{version}-aarch64-apple-darwin.tar.gz"
      sha256 "d5569f2638f841439ce694f1a9b084b9ed07b43db328b0dcdf2d79cd6b9e727f"
      # Ends the installation before any download. `brew upgrade` skips a disabled formula.
      disable! date:    "2026-12-13",
               because: "has no archive for Intel Macs after 0.6.0 (how to build it: https://github.com/kadoppe/pefleet#install)"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/kadoppe/pefleet/releases/download/v#{version}/pefleet-#{version}-aarch64-unknown-linux-musl.tar.gz"
      sha256 "ed6ba3142b3175cad653f8faa5b9389bec5eee51bda7f408eb729373ff12be2a"
    end
    on_intel do
      url "https://github.com/kadoppe/pefleet/releases/download/v#{version}/pefleet-#{version}-x86_64-unknown-linux-musl.tar.gz"
      sha256 "7951d0e6ec9b238835068b25a6c0dda68ef3d9e4061f331c9138a33be82e6dda"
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
