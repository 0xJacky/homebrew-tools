class NginxUi < Formula
  desc     "Yet another Nginx Web UI"
  homepage "https://github.com/0xJacky/nginx-ui"
  license  "AGPL-3.0"

  on_macos do
    on_intel do
      url     "https://github.com/0xJacky/nginx-ui/releases/download/v3.6.1/nginx-ui-macos-64.tar.gz"
      sha256  "e8fdfbde26d8e18dd96a91adc750e467c23e74f7d25901b809489e04a431dfbd"
    end
    on_arm do
      url     "https://github.com/0xJacky/nginx-ui/releases/download/v3.6.1/nginx-ui-macos-arm64-v8a.tar.gz"
      sha256  "a52dfb343da5d6d9c6000c67b7dcf3c39579c24dd69cda5004db70ff80db68f3"
    end
  end

  on_linux do
    on_intel do
      url     "https://github.com/0xJacky/nginx-ui/releases/download/v3.6.1/nginx-ui-linux-64.tar.gz"
      sha256  "48d6cce0cd9738f8fa3edf78ce1661434875b1b87925e5d0890bc17292803861"
    end
    on_arm do
      url     "https://github.com/0xJacky/nginx-ui/releases/download/v3.6.1/nginx-ui-linux-arm64-v8a.tar.gz"
      sha256  "ed7ab32cce8fe8b87a76accd1cb42fa44f6d7e7322f3576a822b962a144c25a9"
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
