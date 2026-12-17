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
      mkStWl = {conf ? null}:
        pkgs.stdenv.mkDerivation {
          pname = "st-wl";
          version = "0.9.3";

          src = self;

          postPatch = ''
            ${pkgs.lib.optionalString (conf != null) ''
              cp ${conf} config.h
              cp ${conf} config.def.h
            ''}
            ${pkgs.lib.optionalString (conf == null) ''
              if [ -f config.h ]; then cp config.h config.def.h; fi
            ''}
            if [ -f patches.h ]; then cp patches.h patches.def.h; fi
          '';

          nativeBuildInputs = with pkgs; [
            pkg-config
            wayland-scanner
            ncurses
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
            libX11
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
    in {
      default = mkStWl {};
      inherit mkStWl;
    });
  };
}
