class Pofile < Formula
  desc "Translate gettext catalogs from the command-line, built for AI agents"
  homepage "https://github.com/0xJacky/pofile"
  version "1.2.0"
  license "MIT"

  on_macos do
    on_intel do
      url "https://github.com/0xJacky/pofile/releases/download/v1.2.0/pofile-darwin-amd64.tar.gz"
      sha256 "0a3e544c30132341247f0f886f91f1d0e1580874aa922c8b1d48f7a66205789b"
    end
    on_arm do
      url "https://github.com/0xJacky/pofile/releases/download/v1.2.0/pofile-darwin-arm64.tar.gz"
      sha256 "703bd13c262845667510637b1ccdef21c1aa06eb1fb71856a9327702c86213e1"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/0xJacky/pofile/releases/download/v1.2.0/pofile-linux-amd64.tar.gz"
      sha256 "8486413eaff5acdf3eff68772f722239250ee0f23cc5ddb8431c2920b4c6767a"
    end
    on_arm do
      url "https://github.com/0xJacky/pofile/releases/download/v1.2.0/pofile-linux-arm64.tar.gz"
      sha256 "84d1aeb03540eebe57024deae87c7139abdc0d82b7af496a19b6337ba8f99142"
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
