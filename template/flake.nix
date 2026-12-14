{
  description = "Typst flake template";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
    flake-utils.url = "github:numtide/flake-utils";

    press.url = "github:RossSmyth/press";
    typst-live.url = "github:ItsEthra/typst-live?ref=v0.7.0";

    beleap-overlay.url = "github:BeLeap/nix-overlay";
  };

  outputs = {
    self,
    nixpkgs,
    flake-utils,
    press,
    typst-live,
    beleap-overlay,
  }:
    flake-utils.lib.eachDefaultSystem (
      system: let
        pkgs = import nixpkgs {
          inherit system;
          overlays = [
            (import press)
            beleap-overlay.overlays.default
          ];
        };
      in rec {
        packages.default = pkgs.buildTypstDocument {
          pname = "main";
          version = "0.1.0";
          name = "main";
          src = ./.;
          fonts = with pkgs; [
            nanum-myeongjo
          ];
        };
        checks.valid-pdf = pkgs.runCommand "main-valid-pdf" {
          nativeBuildInputs = [pkgs.qpdf];
        } ''
          qpdf --check ${packages.default}
          touch "$out"
        '';
        devShells.default = pkgs.mkShell {
          inputsFrom = [packages.default];
          packages = with pkgs; [
            tinymist
            typstyle
            (typst-live.packages.${system}.default)
          ];
        };
      }
    );
}
