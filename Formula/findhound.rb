class Findhound < Formula
  desc "Search AI conversations from every app and jump back into them"
  homepage "https://github.com/ThatGuySam/findhound"
  url "https://github.com/ThatGuySam/findhound/releases/download/findhound-0.1.0/findhound-0.1.0.tar.gz"
  sha256 "0a99803c104fb8a2fa87b5c93a69cc70a0d2e9cc39f781b6b296b4e5df3d95e6"

  depends_on arch: :arm64
  depends_on macos: :sequoia

  def install
    prefix.install "Findhound.app"
    bin.install_symlink prefix/"Findhound.app/Contents/MacOS/finder" => "findhound"
    generate_completions_from_executable(bin/"findhound", "completions", shells: [:bash, :zsh])
  end

  def caveats
    <<~EOS
      Open the app and put it in Applications. Do this after an upgrade too:
        findhound app
      Or search from the terminal:
        findhound refresh
        findhound search calendar import
      After an upgrade, refresh once more to keep searches fast.
      The index stays on this Mac, in ~/Library/Application Support/Findhound.
      Uninstalling leaves the index and the copy in Applications.
    EOS
  end

  test do
    ENV["RECALL_HOME"] = testpath/"store"
    ENV["FINDER_ROOTS"] = ""
    session = "11111111-1111-4111-8111-111111111111"
    (testpath/".claude/projects/x/#{session}.jsonl").write <<~JSON
      {"type":"user","cwd":"/tmp","message":{"content":"Plan the venue visit"}}
    JSON
    assert_match version.to_s, shell_output("#{bin}/findhound --version")
    system bin/"findhound", "refresh"
    assert_match "Plan the venue visit", shell_output("#{bin}/findhound search venue")
  end
end
