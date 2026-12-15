{
  description = "st-wl - simple terminal for Wayland";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = {
    self,
    nixpkgs,
  }: let
    supportedSystems = ["x86_64-linux" "aarch64-linux"];
    forAllSystems = nixpkgs.lib.genAttrs supportedSystems;
  in {
    packages = forAllSystems (system: let
      pkgs = nixpkgs.legacyPackages.${system};
    in {
      default = pkgs.stdenv.mkDerivation {
        pname = "st-wl";
        version = "0.9.3";

        src = self;

        nativeBuildInputs = with pkgs; [
          pkg-config
          wayland-scanner
          ncurses # provides `tic` for `make install`
        ];

        buildInputs = with pkgs; [
          wayland
          wayland-protocols
          libxkbcommon
          pixman
          fontconfig
          freetype
          harfbuzz
          imlib2
          zlib
          libdrm
          xorg.libX11
        ];

        makeFlags = [
          "PREFIX=$(out)"
          "MANPREFIX=$(out)/share/man"
        ];

        preInstall = ''
          export TERMINFO=$out/share/terminfo
          mkdir -p $TERMINFO
        '';

        meta = with pkgs.lib; {
          description = "Simple terminal implementation for Wayland";
          homepage = "https://github.com";
          license = licenses.mit;
          platforms = platforms.linux;
          mainProgram = "st-wl";
        };
      };
    });

    devShells = forAllSystems (system: let
      pkgs = nixpkgs.legacyPackages.${system};
    in {
      default = pkgs.mkShell {
        inputsFrom = [self.packages.${system}.default];
      };
    });
  };
}
