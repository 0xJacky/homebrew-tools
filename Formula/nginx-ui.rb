class NginxUi < Formula
  desc     "Yet another Nginx Web UI"
  homepage "https://github.com/0xJacky/nginx-ui"
  license  "AGPL-3.0"

  on_macos do
    on_intel do
      url     "https://github.com/0xJacky/nginx-ui/releases/download/v3.2.0/nginx-ui-macos-64.tar.gz"
      sha256  "6842a41bb39e81ac5d1aef4c1324472b7a677e770a4c6a6142543c395f3d96ef"
    end
    on_arm do
      url     "https://github.com/0xJacky/nginx-ui/releases/download/v3.2.0/nginx-ui-macos-arm64-v8a.tar.gz"
      sha256  "774695d17d3ab30b749b03000ee0bef312159ad027ce5cf93ece3099cdfd971d"
    end
  end

  on_linux do
    on_intel do
      url     "https://github.com/0xJacky/nginx-ui/releases/download/v3.2.0/nginx-ui-linux-64.tar.gz"
      sha256  "b68e6a535456582fd600dfaa5a01846e6cbd83760a2147aa132c15d84a6f35fb"
    end
    on_arm do
      url     "https://github.com/0xJacky/nginx-ui/releases/download/v3.2.0/nginx-ui-linux-arm64-v8a.tar.gz"
      sha256  "4bc1952831a1af96790049f1f9641a1b8a17dc3d19ceadcd3e247c3548855fdb"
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
