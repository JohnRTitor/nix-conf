{
  description = "NixOS configuration of JohnRTitor (Hyprland, Secure-Boot)";

  inputs = {
    ### CORE REPOSITORIES ###
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst"; # Unstable NixOS system (default)
    nixpkgs-master.url = "github:NixOS/nixpkgs/master"; # Master branch of nixpkgs, to get the absolute latest packages

    # Flake for patching Nixpkgs
    nixpkgs-patcher.url = "github:gepbird/nixpkgs-patcher";
    # Example:
    # nixpkgs-patch-foo = {
    #   url = "https://github.com/NixOS/nixpkgs/pull/123456.diff";
    #   flake = false;
    # };
    nixpkgs-patch-bcachefs-module = {
      url = "https://github.com/NixOS/nixpkgs/commit/4d2dabf5a95f0c2c8d1024479ed2223f9db7a116.patch?full_index=1";
      flake = false;
    };
    nixpkgs-patch-hyprland-module = {
      url = "https://github.com/NixOS/nixpkgs/commit/e39191632b474fcf86ca2a037ca9bb325c7f5a15.patch?full_index=1";
      flake = false;
    };
    nixpkgs-patch-limine-module = {
      url = "https://github.com/NixOS/nixpkgs/commit/4981f0e5d3e941f9c69b499da37f64e7b2a1fe55.patch?full_index=1";
      flake = false;
    };
    # Local patch: update opencode to 2.4.4 (package.nix only)
    nixpkgs-patch-opencode = {
      url = "path:./patches/opencode-2.4.4.patch";
      flake = false;
    };

    ### NIX ECOSYSTEM & UTILS ###
    flake-parts = {
      url = "github:hercules-ci/flake-parts"; # Flake parts for easy flake management
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    flake-compat.url = "github:NixOS/flake-compat"; # Flake compat for non-Flake users

    chaotic = {
      url = "github:chaotic-cx/nyx/nyxpkgs-unstable"; # For cachyos kernel
      inputs.home-manager.follows = "home-manager";
    };

    nur = {
      url = "github:nix-community/NUR"; # Nix User Repository, for community packages
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };

    determinate-nix = {
      url = "github:DeterminateSystems/nix-src";
      # This can sometimes cause build failure due to using overlays internally
      # inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    ### SYSTEM COMPONENTS & SERVICES ###
    home-manager = {
      url = "github:nix-community/home-manager/master"; # Home Manager, manage user configuration and home directories like a pro
      inputs.nixpkgs.follows = "nixpkgs"; # Must follow nixpkgs, else will cause conflicts with the system
    };

    lanzaboote = {
      # Lanzaboote module used for Secure-Boot implementation
      url = "github:nix-community/lanzaboote/v0.4.2";
      # If follows nixpkgs cause issues with package versions and boot experience, remove this
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
      inputs.flake-compat.follows = "flake-compat";
    };

    nix-flatpak.url = "github:gmodena/nix-flatpak/latest"; # Declarative Flatpak support for NixOS

    ### DESKTOP ENVIRONMENT & WINDOW MANAGER ###
    hyprland = {
      url = "github:hyprwm/Hyprland";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    loaf-fm = {
      url = "github:m-uvex/loaf-fm";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nmrs-gui = {
      url = "github:freedesktop-rs/nmrs-gui";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    xdg-desktop-portal-gtk4 = {
      url = "github:johnrtitor/xdg-desktop-portal-gtk4";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
      inputs.flake-compat.follows = "flake-compat";
    };

    ananicy-rs = {
      url = "github:johnrtitor/ananicy-rs";
      inputs.flake-parts.follows = "flake-parts";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    stylix = {
      url = "github:nix-community/stylix";
      inputs.flake-parts.follows = "flake-parts";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.nur.follows = "nur";
    };

    ### USER PACKAGES & APPS ###
    # zsh-pulse: incremental syntax highlighting for zsh, in Rust.
    # A local checkout, so the plugin can be rebuilt while it is being worked
    # on.
    zsh-pulse = {
      url = "github:johnrtitor/zsh-pulse";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:youwen5/zen-browser-flake"; # Latest Zen Browser binary
      inputs.nixpkgs.follows = "nixpkgs";
    };

    noctalia = {
      url = "github:noctalia-dev/noctalia"; # Latest Noctalia
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-vscode-extensions = {
      url = "github:nix-community/nix-vscode-extensions"; # Grab latest VScode extensions as a package;
      inputs.nixpkgs.follows = "nixpkgs";
    };

    llm-agents = {
      url = "github:numtide/llm-agents.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    odysseus = {
      url = "github:JohnRTitor/odysseus/nix";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-compat.follows = "flake-compat";
    };

    ### NON-FLAKE REPOSITORIES ###
    platomav-microcode = {
      url = "github:platomav/CPUMicrocodes"; # For getting latest AMD microcode updates
      flake = false;
    };
  };

  outputs = inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; } { imports = [ ./flake ]; };

  ### Flake specific Nix configuration ###
  nixConfig = {
    # Allows the user to use these caches when using `nix run <thisFlake>`.
    extra-substituters = [
      "https://devenv.cachix.org"
      "https://hyprland.cachix.org"
      "https://nix-community.cachix.org"
      "https://johnrtitor.cachix.org"
      "https://cache.numtide.com"
      "https://install.determinate.systems"
      # "https://cache.flakehub.com" # requires login
      "https://nyx-cache.chaotic.cx/"
    ];
    extra-trusted-public-keys = [
      "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw="
      "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "johnrtitor.cachix.org-1:CCJikn7FNkt2G4h2k1CmAaRzmNN+efiv349u/Hf93to="
      "cache.flakehub.com-3:hJuILl5sVK4iKm86JzgdXW12Y2Hwd5G07qKtHTOcDCM="
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      "nyx-cache.chaotic.cx:dJxTrgMC3V3cFfyIiBQDQorG6k1LsqurH/srpMSq7qk="
    ];
  };
}
