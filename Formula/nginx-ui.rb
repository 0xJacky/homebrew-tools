class NginxUi < Formula
  desc     "Yet another Nginx Web UI"
  homepage "https://github.com/0xJacky/nginx-ui"
  license  "AGPL-3.0"

  on_macos do
    on_intel do
      url     "https://github.com/0xJacky/nginx-ui/releases/download/v3.6.0/nginx-ui-macos-64.tar.gz"
      sha256  "d26f288a37446a54075bcd69abb8972f99f48a0c6602d69eb35373460a9dce06"
    end
    on_arm do
      url     "https://github.com/0xJacky/nginx-ui/releases/download/v3.6.0/nginx-ui-macos-arm64-v8a.tar.gz"
      sha256  "8e8765b544e97e2414801f8b9e9db153e2f67484cbe617a87afad6d4f5f3159f"
    end
  end

  on_linux do
    on_intel do
      url     "https://github.com/0xJacky/nginx-ui/releases/download/v3.6.0/nginx-ui-linux-64.tar.gz"
      sha256  "3ca1b5d197c0c4d3037ee3451928433810db35298a217a59ded7292ad99ff7da"
    end
    on_arm do
      url     "https://github.com/0xJacky/nginx-ui/releases/download/v3.6.0/nginx-ui-linux-arm64-v8a.tar.gz"
      sha256  "9625f546b82ee312e893a644fcc86421deb6d0211006829a7a9610f28819b924"
    end
  end

  def install
    bin.install "nginx-ui"

    # Create configuration directory
    (etc/"nginx-ui").mkpath

    # Create default configuration file if it doesn't exist
    config_file = etc/"nginx-ui/app.ini"
    unless config_file.exist?
      config_file.write <<~EOS
        [app]
        PageSize = 10

        [server]
        Host = 0.0.0.0
        Port = 9000
        RunMode = release

        [cert]
        HTTPChallengePort = 9180

        [terminal]
        StartCmd = login
      EOS
    end

    # Create data directory
    (var/"nginx-ui").mkpath
  end

  post_install_steps do
    # Ensure correct permissions
    set_permissions "nginx-ui", "0755", base: :var, recursive: false
  end

  service do
    run [opt_bin/"nginx-ui", "serve", "--config", etc/"nginx-ui/app.ini"]
    keep_alive true
    working_dir var/"nginx-ui"
    log_path var/"log/nginx-ui.log"
    error_log_path var/"log/nginx-ui.err.log"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/nginx-ui --version")
  end
end
