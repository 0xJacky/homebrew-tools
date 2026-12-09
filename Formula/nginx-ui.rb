class NginxUi < Formula
  desc     "Yet another Nginx Web UI"
  homepage "https://github.com/0xJacky/nginx-ui"
  license  "AGPL-3.0"

  on_macos do
    on_intel do
      url     "https://github.com/0xJacky/nginx-ui/releases/download/v3.1.0/nginx-ui-macos-64.tar.gz"
      sha256  "4bd1cfe0fefa4e6cd89daf8cc3e644110bc52f4f3c716c0accd1f1cc57a0c1b5"
    end
    on_arm do
      url     "https://github.com/0xJacky/nginx-ui/releases/download/v3.1.0/nginx-ui-macos-arm64-v8a.tar.gz"
      sha256  "efbdcccbfe40a31267875c23a4c7b8b7bbb7b6ce655ab507bcb4bc7fe385225f"
    end
  end

  on_linux do
    on_intel do
      url     "https://github.com/0xJacky/nginx-ui/releases/download/v3.1.0/nginx-ui-linux-64.tar.gz"
      sha256  "1aa0967ec61768b850e8bc218606545d6adb6192aceabc6b2d92362d2ca71ec1"
    end
    on_arm do
      url     "https://github.com/0xJacky/nginx-ui/releases/download/v3.1.0/nginx-ui-linux-arm64-v8a.tar.gz"
      sha256  "5afc8f472f74a620a0f6de9f0e9c21d4fe53e083d476bf6fcad5ebb1cc936bd1"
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
