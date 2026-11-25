{
  description = "PolePole Software Ventures — Static Web Page (GitHub Pages + Tailwind CSS)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAllSystems (pkgs: rec {
        site = pkgs.stdenvNoCC.mkDerivation {
          pname = "polepole-webpage";
          version = "1.0.0";
          src = self;

          nativeBuildInputs = [ pkgs.tailwindcss_4 ];

          buildPhase = ''
            runHook preBuild
            mkdir -p assets/css
            tailwindcss -i ./src/input.css -o ./assets/css/styles.css --minify
            runHook postBuild
          '';

          installPhase = ''
            runHook preInstall
            mkdir -p "$out/assets/css"
            cp index.html "$out/"
            cp CNAME "$out/"
            cp .nojekyll "$out/"
            cp assets/css/styles.css "$out/assets/css/"
            cp -r assets/images "$out/assets/"
            runHook postInstall
          '';
        };

        default = site;
      });

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          name = "polepole-webpage";

          packages = with pkgs; [
            tailwindcss_4
            nodejs_22
            python3
            imagemagick
          ];

          shellHook = ''
            echo "PolePole Software Ventures dev shell ready."
            echo "  tailwindcss $(tailwindcss --help 2>/dev/null | head -n 1 || true)"
            echo "  Commands: npm run dev | npm run build | npm run serve"
          '';
        };
      });
    };
}
