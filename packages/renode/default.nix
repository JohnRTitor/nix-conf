{
  buildDotnetModule,
  cairo,
  cmake,
  dconf,
  dotnetCorePackages,
  fetchFromGitHub,
  fetchNpmDeps,
  fetchpatch,
  fetchurl,
  gcc,
  gdk-pixbuf,
  glib,
  glibcLocalesUtf8,
  gtk3-x11,
  gtk3,
  lib,
  libayatana-appindicator,
  libpng,
  libx11,
  libxcb,
  libxrandr,
  nodejs_24,
  npmHooks,
  patchelf,
  python313Packages,
  stdenv,
  unzip,
  webkitgtk_4_1,
}:

let
  hostArch =
    if stdenv.hostPlatform.isx86 then
      "i386"
    else if stdenv.hostPlatform.isAarch64 then
      "aarch64"
    else
      throw "renode: unsupported host architecture ${stdenv.hostPlatform.system}";
  rid = dotnetCorePackages.systemToDotnetRid stdenv.hostPlatform.system;
  llvmDisasLib =
    if stdenv.hostPlatform.isAarch64 then "libllvm-disas-aarch64.so" else "libllvm-disas.so";

  targetFramework = "net10.0";
  dotnet-sdk = dotnetCorePackages.sdk_10_0;
  dotnet-runtime = dotnetCorePackages.runtime_10_0;

  resources = fetchFromGitHub {
    owner = "renode";
    repo = "renode-resources";
    rev = "14b80cde0a136b684f316eb7f6a31aeaae0684bf";
    hash = "sha256-OdRNcvFnpAMGnxIYH9brmHKREVp3gICqGjM3sJC1SEI=";
  };

  renodeSrc = fetchFromGitHub {
    owner = "renode";
    repo = "renode";
    rev = "e91f8232b77f0b73d8f0804da6d2b231be4af046";
    hash = "sha256-QjzeRsg4U7edm/gZ5QNjDK0zPuKkKXuv24G9Q20FuWE=";
    fetchSubmodules = true;
  };

  # Renode's web UI (src/UI submodule, https://github.com/antmicro/renode-ui).
  # Upstream's `build.sh --ui` builds the frontend, then runs
  # `neu build --embed-resources`, which embeds it into a Neutralinojs server
  # binary that Renode launches from platform-lib/<rid>/renode-ui.
  # The frontend's `renode-ws-api` dependency is a pinned tarball published
  # from ws-api/ts (see src/UI/frontend/package.json), so ws-api does not
  # need a separate build here.
  uiRid =
    if stdenv.hostPlatform.isAarch64 then
      "linux_arm64"
    else if stdenv.hostPlatform.isx86_64 then
      "linux_x64"
    else
      throw "renode: unsupported host architecture ${stdenv.hostPlatform.system}";

  # The renode-ui npm dependencies and Neutralinojs binaries, fetched
  # from the derivation's src, so that renode-unstable (which overrides
  # src, and with it the UI lockfiles) can override their hashes separately.
  # The Neutralinojs server binary and client library correspond to
  # cli.binaryVersion/clientVersion in
  # src/UI/neutralino/neutralino.config.json (`neu update` would normally
  # download these).
  renodeUiDepsFor =
    finalAttrs:
    let
      inherit (finalAttrs) renodeUiNeutralinoVersion;
    in
    {
      frontendNpmDeps = fetchNpmDeps {
        name = "renode-ui-frontend-npm-deps";
        src = finalAttrs.src;
        sourceRoot = "${finalAttrs.src.name}/src/UI/frontend";
        hash = finalAttrs.renodeUiFrontendNpmDepsHash;
      };

      neutralinoNpmDeps = fetchNpmDeps {
        name = "renode-ui-neutralino-npm-deps";
        src = finalAttrs.src;
        sourceRoot = "${finalAttrs.src.name}/src/UI/neutralino";
        hash = finalAttrs.renodeUiNeutralinoNpmDepsHash;
      };

      neutralinoBinaries = fetchurl {
        url = "https://github.com/neutralinojs/neutralinojs/releases/download/v${renodeUiNeutralinoVersion}/neutralinojs-v${renodeUiNeutralinoVersion}.zip";
        hash = finalAttrs.renodeUiNeutralinoBinariesHash;
      };

      neutralinoClient = fetchurl {
        url = "https://github.com/neutralinojs/neutralino.js/releases/download/v${renodeUiNeutralinoVersion}/neutralino.js";
        hash = finalAttrs.renodeUiNeutralinoClientHash;
      };

      neutralinoClientTypes = fetchurl {
        url = "https://github.com/neutralinojs/neutralino.js/releases/download/v${renodeUiNeutralinoVersion}/neutralino.d.ts";
        hash = finalAttrs.renodeUiNeutralinoClientTypesHash;
      };
    };

  # Libraries renode-ui links against, plus the ones it dlopen()s at runtime
  # (webkitgtk and appindicator, as in renode-bin).
  renodeUiLibs = [
    (lib.getLib stdenv.cc.cc)
    cairo
    gdk-pixbuf
    glib
    gtk3
    libpng
    libx11
    libxcb
    libxrandr
    webkitgtk_4_1
    libayatana-appindicator
  ];

  pythonLibs =
    with python313Packages;
    makePythonPath [
      construct
      psutil
      pyyaml
      requests
      tkinter
      telnetlib3

      # from tools/csv2resd/requirements.txt
      construct

      # from tools/execution_tracer/requirements.txt
      pyelftools

      (robotframework.overridePythonAttrs (oldAttrs: {
        version = "6.1";
        src = fetchFromGitHub {
          owner = "robotframework";
          repo = "robotframework";
          rev = "v6.1";
          hash = "sha256-l1VupBKi52UWqJMisT2CVnXph3fGxB63mBVvYdM1NWE=";
        };
        patches = (oldAttrs.patches or [ ]) ++ [
          (fetchpatch {
            # utest: Improve filtering of output sugar for Python 3.13+
            name = "python3.13-support.patch";
            url = "https://github.com/robotframework/robotframework/commit/921e352556dc8538b72de1e693e2a244d420a26d.patch";
            hash = "sha256-aSaror26x4kVkLVetPEbrJG4H1zstHsNWqmwqOys3zo=";
          })
        ];
      }))
    ];

in
buildDotnetModule (finalAttrs: {
  pname = "renode";
  version = "1.17.1";

  src = renodeSrc;

  # renode-ui dependency hashes. When a version bump changes the UI
  # lockfiles or neutralino.config.json, replace mismatching hashes
  # with the "got:" hash from the build failure.
  renodeUiFrontendNpmDepsHash = "sha256-eJzXMHbOiMnNQMu9gV2MAqVLhgs4zeoN9XwiKoE13O4=";
  renodeUiNeutralinoNpmDepsHash = "sha256-65Y/N4NoQnH2Sj9x5AbqKvgWYe+7KIH9JWNS3IX2bJM=";
  renodeUiNeutralinoVersion = "6.4.0";
  renodeUiNeutralinoBinariesHash = "sha256-TcD627J7QsXOj48jv1WrLBlYzXSOlaEGYJxT+eP8Ckg=";
  renodeUiNeutralinoClientHash = "sha256-LEJ/JYWsMuPXQbsYAIv+xs8zyOrGzQi6FGI4W+G8LQg=";
  renodeUiNeutralinoClientTypesHash = "sha256-lW0Qk3Rl9+L6ON2+XbxCU2pSZ14is8GHZppOoobtny4=";

  disallowedReferences = [
    cmake
    gcc
    dotnet-sdk
  ];

  projectFile = "src/Renode/Renode.csproj";

  inherit dotnet-sdk dotnet-runtime;

  nugetDeps = ./deps.json;

  patches = [ ./renode-test.patch ];

  dotnetFlags = [
    "-p:Architecture=${hostArch}"
    "-p:Version=${lib.head (lib.splitString "-" finalAttrs.version)}"
    "-p:InformationalVersion=${finalAttrs.version}+git${finalAttrs.src.rev}"
    # this removes the Microsoft.WindowsDesktop.App.Ref dependency
    "-p:EnableWindowsTargeting=false"
  ];

  dotnetInstallFlags = [ "-p:TargetFramework=${targetFramework}" ];

  installPath = "${placeholder "out"}/lib/renode";

  postPatch =
    let
      uiDeps = renodeUiDepsFor finalAttrs;
    in
    ''
      # https://github.com/dotnet/roslyn/issues/37379#issuecomment-513371985
      cat << 'EOF' > Directory.Build.props
      <Project>
        <ItemGroup>
          <SourceRoot Include="$(MSBuildThisFileDirectory)/"/>
        </ItemGroup>
      </Project>
      EOF

      cat << EOF > Directory.Build.targets
      <Project>
        <PropertyGroup>
          <TargetFrameworks>${targetFramework}</TargetFrameworks>
          <EnableWindowsTargeting>true</EnableWindowsTargeting>
        </PropertyGroup>
      </Project>
      EOF

      patchShebangs build.sh tools/

      # Install renode-ui's npm dependencies offline (the frontend and the
      # Neutralinojs builder in src/UI/neutralino).
      (
        local postPatchHooks=() # written to by npmConfigHook
        source ${npmHooks.npmConfigHook}/nix-support/setup-hook
        npmRoot=src/UI/frontend npmDeps=${uiDeps.frontendNpmDeps} npmConfigHook
        npmRoot=src/UI/neutralino npmDeps=${uiDeps.neutralinoNpmDeps} npmConfigHook
      )
    '';

  # Only optional native dependencies (fsevents, bufferutil, ...) have
  # install scripts, and renode-ui does not need them to build.
  npmRebuildFlags = [ "--ignore-scripts" ];

  nativeBuildInputs = [
    cmake
    gcc
    nodejs_24
    patchelf
    unzip
  ];

  runtimeDeps = [
    gtk3

    # renode-ui, which Renode launches as a child process, dlopen()s these
    webkitgtk_4_1
    libayatana-appindicator
  ];

  dontUseCmakeConfigure = true;

  enableParallelBuilding = false;

  preBuild =
    let
      uiDeps = renodeUiDepsFor finalAttrs;
    in
    ''
      mkdir -p lib/resources
      ln -s ${resources}/* lib/resources/

      pushd tools/building
      ./check_weak_implementations.sh
      popd

      CORES_PATH="$PWD/src/Infrastructure/src/Emulator/Cores"
      NATIVE_CORES_BUILD_PATH="$CORES_PATH/obj/Release/${rid}"
      NATIVE_CORES_BIN_PATH="$CORES_PATH/bin/Release/${rid}"
      mkdir -p "$NATIVE_CORES_BIN_PATH"

    ''
    + lib.optionalString (hostArch == "i386") ''
      mkdir -p "$NATIVE_CORES_BUILD_PATH/virt"
      pushd "$NATIVE_CORES_BUILD_PATH/virt"
      cmake -DCMAKE_BUILD_TYPE=Release "$CORES_PATH/virt"
      cmake --build . -j$NIX_BUILD_CORES
      cp -v *.so "$NATIVE_CORES_BIN_PATH/"
      popd

    ''
    + ''
      CORES=(arm.le arm.be arm64.le arm-m.le arm-m.be ppc.le ppc.be ppc64.le ppc64.be i386.le x86_64.le riscv.le riscv64.le sparc.le sparc.be xtensa.le arm-experimental.le)
      for core_config in "''${CORES[@]}"; do
        CORE="$(echo $core_config | cut -d '.' -f 1)"
        ENDIAN="$(echo $core_config | cut -d '.' -f 2)"
        BITS=32
        if [[ $CORE =~ "64" || $CORE =~ ^arm-experimental ]]; then
          BITS=64
        fi

        CMAKE_CONF_FLAGS="-DTARGET_ARCH=$CORE -DTARGET_WORD_SIZE=$BITS -DCMAKE_BUILD_TYPE=Release"
        if [[ $ENDIAN == "be" ]]; then
          CMAKE_CONF_FLAGS+=" -DTARGET_WORDS_BIGENDIAN=1"
        fi

        CORE_DIR="$NATIVE_CORES_BUILD_PATH/$CORE/$ENDIAN"
        mkdir -p "$CORE_DIR"
        pushd "$CORE_DIR"
        cmake $CMAKE_CONF_FLAGS -DHOST_ARCH=${hostArch} "$CORES_PATH"
        cmake --build . -j$NIX_BUILD_CORES
        cp -v tlib/*.so "$NATIVE_CORES_BIN_PATH/"
        popd
      done

      mkdir -p output/bin/Release/platform-lib
      cp -r "$CORES_PATH/bin/Release/." output/bin/Release/platform-lib
      cp lib/resources/llvm/${llvmDisasLib} output/bin/Release/platform-lib/${rid}/libllvm-disas.so

      # Build Renode UI (src/UI), mirroring upstream build.sh --ui:
      # build the frontend, then bundle it into a Neutralinojs binary.
      # `neu update` would normally download the server binary and client
      # library used below.
      pushd src/UI/frontend
      VITE_DEBUG_BUILD= VITE_NEUTRALINO=true npm run build:web
      popd

      mkdir -p src/UI/neutralino/resources/js src/UI/neutralino/bin
      cp -r src/UI/frontend/build/* src/UI/neutralino/resources/
      cp ${uiDeps.neutralinoClient} src/UI/neutralino/resources/js/neutralino.js
      cp ${uiDeps.neutralinoClientTypes} src/UI/neutralino/resources/js/neutralino.d.ts
      unzip -p ${uiDeps.neutralinoBinaries} neutralino-${uiRid} > src/UI/neutralino/bin/neutralino-${uiRid}
      chmod +x src/UI/neutralino/bin/neutralino-${uiRid}

      pushd src/UI/neutralino
      npm run build:neutralino
      popd

      mkdir -p output/bin/Release/platform-lib/${rid}
      cp src/UI/neutralino/dist/renode-ui/renode-ui-${uiRid} output/bin/Release/platform-lib/${rid}/renode-ui

      # Served by Renode's fs/getui websocket action from the root directory,
      # once the source tree is installed to $out/lib/renode.
      cp src/UI/frontend/build/index.html .

      # Do not install the UI build artifacts (or let dotnet see them).
      rm -rf \
        src/UI/frontend/.svelte-kit \
        src/UI/frontend/build \
        src/UI/frontend/node_modules \
        src/UI/neutralino/dist \
        src/UI/neutralino/node_modules \
        src/UI/neutralino/resources

      unset version versionForDotnet
    '';

  postInstall = ''
    cp -r output/bin/Release/platform-lib $out/lib/renode/

    makeWrapper "$out/lib/renode/platform-lib/${rid}/renode-ui" "$out/bin/renode-ui" \
      --prefix GIO_EXTRA_MODULES : "${lib.getLib dconf}/lib/gio/modules" \
      --suffix LD_LIBRARY_PATH : "${lib.makeLibraryPath ([ gtk3-x11 ] ++ renodeUiLibs)}"

    rm -rf output
    find . -type d \( -name bin -o -name obj \) -prune -exec rm -rf {} +
    mv * .renode-root $out/lib/renode

    makeWrapper "$out/lib/renode/renode-test" "$out/bin/renode-test" \
      --prefix PATH : "$out/lib/renode:${lib.makeBinPath [ dotnet-runtime ]}" \
      --prefix GIO_EXTRA_MODULES : "${lib.getLib dconf}/lib/gio/modules" \
      --suffix LD_LIBRARY_PATH : "${lib.makeLibraryPath [ gtk3-x11 ]}" \
      --prefix PYTHONPATH : "${pythonLibs}" \
      --set LOCALE_ARCHIVE "${glibcLocalesUtf8}/lib/locale/locale-archive"
  '';

  postFixup = ''
    mv $out/bin/Renode $out/bin/renode

    # Point renode-ui at Nix libraries. This runs after fixupPhase, whose
    # shrinkRPATH would drop the libraries renode-ui only dlopen()s at
    # runtime. patchelf preserves its embedded resources (unlike stripping,
    # which corrupts them; buildDotnetModule disables stripping by default).
    patchelf \
      --set-interpreter "${stdenv.cc.bintools.dynamicLinker}" \
      --set-rpath "${lib.makeLibraryPath renodeUiLibs}" \
      "$out/lib/renode/platform-lib/${rid}/renode-ui"
  '';

  executables = [ "Renode" ];

  meta = {
    changelog = "https://github.com/renode/renode/blob/${finalAttrs.src.rev}/CHANGELOG.rst";
    description = "Virtual development framework for complex embedded systems";
    downloadPage = "https://github.com/renode/renode";
    homepage = "https://renode.io";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [
      otavio
      znaniye
      johnrtitor
    ];
    mainProgram = "renode";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
