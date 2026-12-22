class NginxUi < Formula
  desc     "Yet another Nginx Web UI"
  homepage "https://github.com/0xJacky/nginx-ui"
  license  "AGPL-3.0"

  on_macos do
    on_intel do
      url     "https://github.com/0xJacky/nginx-ui/releases/download/v3.3.0/nginx-ui-macos-64.tar.gz"
      sha256  "f1e8a08ae4959f8b01f20c7a5431cdb9884c143ea9ba774f53e32b8e77e9add8"
    end
    on_arm do
      url     "https://github.com/0xJacky/nginx-ui/releases/download/v3.3.0/nginx-ui-macos-arm64-v8a.tar.gz"
      sha256  "f89e8204e90a74bc658c27d8b226605e0da479e1015bd39bc6c4cfb906d29753"
    end
  end

  on_linux do
    on_intel do
      url     "https://github.com/0xJacky/nginx-ui/releases/download/v3.3.0/nginx-ui-linux-64.tar.gz"
      sha256  "6e982b79d94aacd6e27045f4d9c7e59915c899a596516b4b0a535dd019e0622b"
    end
    on_arm do
      url     "https://github.com/0xJacky/nginx-ui/releases/download/v3.3.0/nginx-ui-linux-arm64-v8a.tar.gz"
      sha256  "46da110b517313ac46d1e8fb9079337b7d907f5c623a15813273a148357c5838"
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
