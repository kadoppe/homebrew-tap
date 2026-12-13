# packaging/formula.sh in the repository of pefleet fills in the version and the checksums of a release.
class Pefleet < Formula
  desc "Drive parallel coding agents from a queue of goals"
  homepage "https://github.com/kadoppe/pefleet"
  version "0.4.0"
  license "MIT"

  # The extensions need it. macOS has had one since Sequoia.
  uses_from_macos "jq", since: :sequoia

  on_macos do
    on_arm do
      url "https://github.com/kadoppe/pefleet/releases/download/v#{version}/pefleet-#{version}-aarch64-apple-darwin.tar.gz"
      sha256 "5c2bc9aff3a17389169dceadd947170b2fe286db6df73a371cca57dde9fa5a2f"
    end
    on_intel do
      url "https://github.com/kadoppe/pefleet/releases/download/v#{version}/pefleet-#{version}-x86_64-apple-darwin.tar.gz"
      sha256 "8bf7d3aad51c6c4f9d35439da0e009192ed11c9fbccdd1bb3565e1a20cf30e83"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/kadoppe/pefleet/releases/download/v#{version}/pefleet-#{version}-aarch64-unknown-linux-musl.tar.gz"
      sha256 "94230659068d12697ca82e8319bfe30f294ff757448912a00dbae5516456c4f7"
    end
    on_intel do
      url "https://github.com/kadoppe/pefleet/releases/download/v#{version}/pefleet-#{version}-x86_64-unknown-linux-musl.tar.gz"
      sha256 "0b1660f7900326c97d1e2d0224c0a9e2d566cabddbce5469957aac96532f5ed7"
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
    system bin/"pefleet", "add", "hello", "Say hello", "--pipeline", "quick"
    assert_equal "OK", shell_output("#{bin}/pefleet check").strip
  end
end
