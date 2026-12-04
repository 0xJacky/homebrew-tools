class Pofile < Formula
  desc "Translate gettext catalogs from the command-line, built for AI agents"
  homepage "https://github.com/0xJacky/pofile"
  license "MIT"

  on_macos do
    on_intel do
      url "https://github.com/0xJacky/pofile/releases/download/v1.2.1/pofile-darwin-amd64.tar.gz"
      sha256 "7f63b66344614c6f185de6f6368e53ecb6f89facb27d60c60dcb76e25c54d64c"
    end
    on_arm do
      url "https://github.com/0xJacky/pofile/releases/download/v1.2.1/pofile-darwin-arm64.tar.gz"
      sha256 "ccb3a5a38c38ac0168b34cd962261b0d289f275298e0db4315d82f033ca50acf"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/0xJacky/pofile/releases/download/v1.2.1/pofile-linux-amd64.tar.gz"
      sha256 "331bddce8691d639d69a99759aab604d07a8e845fa3956a3d12baee8631dae30"
    end
    on_arm do
      url "https://github.com/0xJacky/pofile/releases/download/v1.2.1/pofile-linux-arm64.tar.gz"
      sha256 "23a01e205fba91ee7e37b24d5f1b44d68af5a253e2ebb30e7c11cf53b6f6e087"
    end
  end

  def install
    bin.install "pofile"
    pkgshare.install "skills"
  end

  def caveats
    <<~EOS
      An agent skill that teaches the translation workflow is installed at
        #{opt_pkgshare}/skills/pofile
      Link it into the skills directory of your agent, for example:
        ln -s #{opt_pkgshare}/skills/pofile ~/.claude/skills/pofile
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pofile --version")

    (testpath/"de.po").write <<~PO
      msgid ""
      msgstr ""
      "Language: de\\n"

      msgid "Hello, world"
      msgstr ""
    PO
    assert_match "Hello, world", shell_output("#{bin}/pofile list #{testpath}/de.po")
  end
end
