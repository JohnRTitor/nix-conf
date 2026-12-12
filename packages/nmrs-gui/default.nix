{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  makeWrapper,
  fontconfig,
  freetype,
  libxkbcommon,
  libx11,
  libxcb,
  wayland,
  vulkan-loader,
}:

let
  # The binary links these at build time; Wayland, Vulkan, fontconfig and
  # freetype are also dlopen'ed at runtime, so they must stay on the search
  # path of the wrapped executable.
  runtimeLibs = [
    fontconfig
    freetype
    libxkbcommon
    libx11
    libxcb
    wayland
    vulkan-loader
  ];
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "nmrs-gui";
  version = "2.3.0";

  src = fetchFromGitHub {
    owner = "freedesktop-rs";
    repo = "nmrs-gui";
    # v2.3.0, pinned to the commit so the embedded version hash is real.
    rev = "8f71f3f7c3d3b1bbf8fa57c9c9fa71b5865857ab";
    hash = "sha256-8zk6Okdhj5q5B6OB7Q1qH835f/BVsJCuIOz8Rx59nh8=";
  };

  cargoHash = "sha256-8YdnwWUWxKY8rT3Pje12AsXjDGKSPNTYTKbZPjMugLw=";

  postPatch = ''
    # rust-toolchain.toml pins the rustup channel, which clashes with the
    # nixpkgs rustc that rustPlatform provides.
    rm rust-toolchain.toml

    # build.rs asks git for the commit hash, but the fetched source has no
    # .git directory (and git is not in the build sandbox), so --version
    # would report "unknown". Fall back to the fetched revision instead.
    substituteInPlace build.rs \
      --replace-fail 'String::from("unknown")' 'String::from("${lib.substring 0 7 finalAttrs.src.rev}")'
  '';

  nativeBuildInputs = [
    pkg-config
    makeWrapper
  ];

  buildInputs = runtimeLibs;

  postInstall = ''
    install -Dm644 nmrs.desktop -t $out/share/applications
    install -Dm644 assets/nmrs.svg -t $out/share/icons/hicolor/scalable/apps
    install -Dm644 nmrs-tray.service -t $out/lib/systemd/user
    substituteInPlace $out/lib/systemd/user/nmrs-tray.service \
      --replace-fail /usr/bin/nmrs-gui $out/bin/nmrs-gui
    wrapProgram $out/bin/nmrs-gui --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath runtimeLibs}
  '';

  # The binary needs a display to open a window, but --version only prints
  # the crate version and the embedded commit, so it catches a broken binary.
  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    $out/bin/nmrs-gui --version
    runHook postInstallCheck
  '';

  meta = {
    description = "NetworkManager client built on nmrs and gpui";
    homepage = "https://github.com/freedesktop-rs/nmrs-gui";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ johnrtitor ];
    mainProgram = "nmrs-gui";
    platforms = lib.platforms.linux;
  };
})
