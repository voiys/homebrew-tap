class TigerTla < Formula
  desc "TLA+ and PlusCal model checker, compatible with TLC"
  homepage "https://github.com/voiys/tiger-tla"
  version "0.20.1"
  license :cannot_represent

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/voiys/tiger-tla/releases/download/v0.20.1/tiger-tla-aarch64-macos.tar.gz"
      sha256 "5f0ac1e3d6a9920c80b5dfa8ff36bc009d6df75b328d34a957cda592187f2dae"
    else
      url "https://github.com/voiys/tiger-tla/releases/download/v0.20.1/tiger-tla-x86_64-macos.tar.gz"
      sha256 "b63553c8c0c1d96e02cb6e83a24106f693e6645b3ccdadbdb48c862e6aef3614"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/voiys/tiger-tla/releases/download/v0.20.1/tiger-tla-aarch64-linux-musl.tar.gz"
      sha256 "21c8fff7e96ed9f6cd6ae27606f34d81a3c3ba24502c06df53dc2fea0c0089ef"
    else
      url "https://github.com/voiys/tiger-tla/releases/download/v0.20.1/tiger-tla-x86_64-linux-musl.tar.gz"
      sha256 "19d595829ca980f58cb358061d6f201bbed1e378a65afddaba89635587146325"
    end
  end

  def install
    if File.exist?("ttla")
      bin.install "ttla"
    else
      bin.install "tiger-tla" => "ttla"
    end
    bin.install_symlink "ttla" => "tiger-tla"
    lib.install "lib/libtiger_tla.a" if File.exist?("lib/libtiger_tla.a")
    lib.install Dir["lib/libtiger_tla*.dylib", "lib/libtiger_tla*.so*"]
    (lib/"pkgconfig").install "lib/pkgconfig/tiger_tla.pc" if File.exist?("lib/pkgconfig/tiger_tla.pc")
    include.install "include/tiger_tla.h" if File.exist?("include/tiger_tla.h")
    include.install "include/tiger_tla.hpp" if File.exist?("include/tiger_tla.hpp")
  end

  test do
    assert_match "tiger-tla", shell_output("#{bin}/ttla --version")
    assert_match "tiger-tla", shell_output("#{bin}/tiger-tla --version")
    (testpath/"Smoke.tla").write <<~TLA
      ---- MODULE Smoke ----
      EXTENDS Naturals
      VARIABLE x
      Init == x = 0
      Next == x < 3 /\\ x' = x + 1
      Inv == x <= 3
      ====
    TLA
    (testpath/"Smoke.cfg").write <<~CFG
      INIT Init
      NEXT Next
      INVARIANT Inv
      CHECK_DEADLOCK FALSE
    CFG
    assert_match "4 distinct states", shell_output("#{bin}/ttla -workers 1 #{testpath}/Smoke.tla")
  end
end
