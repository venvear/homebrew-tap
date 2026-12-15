class Corelocks < Formula
  include Language::Python::Shebang

  desc "Queue that shares CPU cores and memory between heavy commands of AI agents"
  homepage "https://github.com/venvear/corelocks"
  url "https://github.com/venvear/corelocks/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "aa5ef6d322736dd4b994616ca3eaa8910af0ad5388d7b03be69b31272b0f41d9"
  license "Apache-2.0"

  depends_on "python@3.14"

  on_linux do
    depends_on "procps"
  end

  def install
    rewrite_shebang detected_python_shebang, "bin/corelocks"
    libexec.install "bin", "corelocks", "integrations"
    pkgshare.install "config.example.ini"
    bin.install_symlink libexec/"bin/corelocks"
  end

  def caveats
    <<~EOS
      corelocks works without a config. To change settings:
        mkdir -p ~/.config/corelocks
        cp #{opt_pkgshare}/config.example.ini ~/.config/corelocks/config.ini
    EOS
  end

  service do
    run [opt_bin/"corelocks", "board"]
    keep_alive true
    log_path var/"log/corelocks-board.log"
    error_log_path var/"log/corelocks-board.log"
  end

  test do
    ENV["CORELOCKS_DIR"] = testpath/"state"
    ENV["CORELOCKS_CONFIG"] = testpath/"none.ini"
    assert_match version.to_s, shell_output("#{bin}/corelocks --version")
    assert_equal "ran\n", shell_output("#{bin}/corelocks run --cores 1 -- echo ran")
    assert_match '"ev":"end"', (testpath/"state/events.jsonl").read
  end
end
