class NginxUi < Formula
  desc     "Yet another Nginx Web UI"
  homepage "https://github.com/0xJacky/nginx-ui"
  license  "AGPL-3.0"

  on_macos do
    on_intel do
      url     "https://github.com/0xJacky/nginx-ui/releases/download/v3.4.0/nginx-ui-macos-64.tar.gz"
      sha256  "66a5ab66dfd83dc548ca9fecf0393928e4889bb65db581a0147a1288c77294ed"
    end
    on_arm do
      url     "https://github.com/0xJacky/nginx-ui/releases/download/v3.4.0/nginx-ui-macos-arm64-v8a.tar.gz"
      sha256  "09f0af955cb9ae18c89db39811ea868fdb3d094f22fb081d4d937eec7759fad3"
    end
  end

  on_linux do
    on_intel do
      url     "https://github.com/0xJacky/nginx-ui/releases/download/v3.4.0/nginx-ui-linux-64.tar.gz"
      sha256  "96ea4aa4164b099decb3518fb67f5c444c41056979e2ca008c1b8dadb5ef9b15"
    end
    on_arm do
      url     "https://github.com/0xJacky/nginx-ui/releases/download/v3.4.0/nginx-ui-linux-arm64-v8a.tar.gz"
      sha256  "2f711d30d1fae781eda1d55e4767fcd3fdf4dd991beabbdffb554376e156c7ff"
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
