{
  description = "NodeJS Development Environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nvim-config-pkg = {
      url = "github:SawyerHopkins/nvim-config";
      flake = false;
    };
    nvim-treesitter = {
      url = "github:nvim-treesitter/nvim-treesitter";
      flake = false;
    };
    user-config = {
      url = "path:./config.nix";
      flake = false;
    };
  };

  outputs = {
    self,
    nixpkgs,
    user-config,
    nvim-config-pkg,
    nvim-treesitter
  }:
  let
    userConfig = import (user-config);
    supportedSystems = ["aarch64-linux"];
    forAllSystems = f: nixpkgs.lib.genAttrs supportedSystems f;
    pkgsFor = system: import nixpkgs {
      inherit system;
      config.allowUnfree = true;
    };
  in
  {
    packages = forAllSystems (system: {
      nvim-ts-runtime = (pkgsFor system).callPackage ./tree-sitter.nix {
        queriesSrc = nvim-treesitter;
      };
    });

    devShells = forAllSystems (system: {
      default = import ./shell.nix {
        pkgs = pkgsFor system;
        tsRuntime = self.packages.${system}.nvim-ts-runtime;
        nvimConfig = nvim-config-pkg;
        userConfig = userConfig;
      };
    });
  };
}
