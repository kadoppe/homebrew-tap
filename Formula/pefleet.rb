# packaging/formula.sh in the repository of pefleet fills in the version and the checksums of a release.
class Pefleet < Formula
  desc "Drive parallel coding agents from a queue of goals"
  homepage "https://github.com/kadoppe/pefleet"
  version "0.5.0"
  license "MIT"

  # The extensions need it. macOS has had one since Sequoia.
  uses_from_macos "jq", since: :sequoia

  on_macos do
    on_arm do
      url "https://github.com/kadoppe/pefleet/releases/download/v#{version}/pefleet-#{version}-aarch64-apple-darwin.tar.gz"
      sha256 "fce201d23709e43a80904c4fb715fae0b5b27082f9f2ed43b202957a225c6ef1"
    end
    on_intel do
      url "https://github.com/kadoppe/pefleet/releases/download/v#{version}/pefleet-#{version}-x86_64-apple-darwin.tar.gz"
      sha256 "cbd5fc22e6a3bff6a358ad56986931967513a12ffc935097d87701f164e8ca94"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/kadoppe/pefleet/releases/download/v#{version}/pefleet-#{version}-aarch64-unknown-linux-musl.tar.gz"
      sha256 "2366587aa734b1fdf3980079ba82a9f5a6ecd908c4aa6b64c2832e4409dad0d0"
    end
    on_intel do
      url "https://github.com/kadoppe/pefleet/releases/download/v#{version}/pefleet-#{version}-x86_64-unknown-linux-musl.tar.gz"
      sha256 "bb7e9011db62aead41475b54be9db4f9a43d5aed0ec63e38c1287a7d48f17613"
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
    assert_equal "OK", shell_output("#{bin}/pefleet check").strip
  end
end
