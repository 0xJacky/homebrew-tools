class NginxUi < Formula
  desc     "Yet another Nginx Web UI"
  homepage "https://github.com/0xJacky/nginx-ui"
  license  "AGPL-3.0"

  on_macos do
    on_intel do
      url     "https://github.com/0xJacky/nginx-ui/releases/download/v3.5.0/nginx-ui-macos-64.tar.gz"
      sha256  "57e4e296fd9e73cbed6d2a2351b15613322c623b4f11e29db87d50b371d978fd"
    end
    on_arm do
      url     "https://github.com/0xJacky/nginx-ui/releases/download/v3.5.0/nginx-ui-macos-arm64-v8a.tar.gz"
      sha256  "eaffca1400e52d06a49b687f08f3a37449c938e0770d47e3c814b8f287c889cc"
    end
  end

  on_linux do
    on_intel do
      url     "https://github.com/0xJacky/nginx-ui/releases/download/v3.5.0/nginx-ui-linux-64.tar.gz"
      sha256  "23ebf07897e2279210b037b369f3a2649b0d06ddbc4c4372b100d66ceeedbcd6"
    end
    on_arm do
      url     "https://github.com/0xJacky/nginx-ui/releases/download/v3.5.0/nginx-ui-linux-arm64-v8a.tar.gz"
      sha256  "971d61c3a94231376e67919b955dfedae04a84e46203f15281e7e6036f30cc3f"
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
