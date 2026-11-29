class SdCpp < Formula
  desc "Stable Diffusion in pure C/C++ (llama.cpp-style, GGML backend)"
  homepage "https://github.com/leejet/stable-diffusion.cpp"
  version "master-1154-3d0df00"
  # arm64 (Apple Silicon) only; releases are not notarized, Quarantine is stripped below
  url "https://github.com/leejet/stable-diffusion.cpp/releases/download/master-1154-3d0df00/sd-master-3d0df00-bin-Darwin-macOS-26.7.2-arm64.zip"
  license "MIT"

  def caveats
    <<~EOS
      Prebuilt upstream binaries are NOT notarized by Apple. This formula
      clears the quarantine attribute on install; run `sd-cli` at your own trust
      in upstream CI builds.
    EOS
  end

  def install
    files = Dir["**/*"].select { |f| File.file?(f) }
    bins = files.select { |f| File.executable?(f) || f.end_with?(".dylib") }
    odie "no executables found in archive" if bins.empty?
    bin.install bins
    doc.install Dir["*LICENSE*"] if Dir["*LICENSE*"].any?
  end

  def post_install_steps
    # brew's Verified download makes files non-writable; xattr needs write access
    Dir[bin/"*"].each do |f|
      FileUtils.chmod("u+w", f)
      system "/usr/bin/xattr", "-d", "com.apple.quarantine", f rescue nil
    end
  end

  test do
    assert_match "usage", shell_output("#{bin}/sd-cli --help 2>&1", 0).downcase
  end
end
