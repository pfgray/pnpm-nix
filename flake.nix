{
  description = "A Nix flake for building pnpm packages";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/25.05";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        buildPnpmPackageLib = import ./default.nix {
          inherit (pkgs) lib stdenv fetchFromGitHub nodejs makeWrapper;
          pnpm = pkgs.pnpm_9;
        };
      in
      {
        rev = nixpkgs.version;
        # Export the buildPnpmPackage function for other flakes to use
        lib = buildPnpmPackageLib;
        
        # Provide a development shell with necessary tools
        devShells.default = pkgs.mkShell {
          buildInputs = with pkgs; [
            nodejs
            pnpm
            nix
            nixpkgs-fmt
          ];
          
          shellHook = ''
            echo "Development environment for buildPnpmPackage"
            echo "Available tools: nodejs, pnpm, nix, nixpkgs-fmt"
          '';
        };
        
        # Example usage as a package (for testing)
        packages.example = buildPnpmPackageLib.buildPnpmPackage {
          pname = "example";
          version = "0.0.0";
          src = ./example;
          pnpmSha256 = "sha256-5uOCxQJs9vGgrW6bj8y6C6UYMGoCHwLLtGejMkUoCVw=";
        };
      }
    );
}