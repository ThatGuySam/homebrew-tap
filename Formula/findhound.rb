class Findhound < Formula
  desc "Search AI conversations from every app and jump back into them"
  homepage "https://github.com/ThatGuySam/findhound"
  url "https://github.com/ThatGuySam/findhound/releases/download/findhound-0.1.1/findhound-0.1.1.tar.gz"
  sha256 "7a5068f8986c9c9877c47cf79a1c1043aaf62805be3d9f3fefb72c9e0e20d3c8"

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
      If that isn't found, or an older copy answers, this always runs the new one:
        #{opt_bin}/findhound app
      Or search from the terminal:
        findhound refresh
        findhound search calendar import
      After an upgrade, refresh once more to keep searches fast.
      The index stays on this Mac, in ~/Library/Application Support/Findhound.
      Uninstalling leaves the index and the copy in Applications.
    EOS
  end

  test do
    ENV["FINDHOUND_HOME"] = testpath/"store"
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
