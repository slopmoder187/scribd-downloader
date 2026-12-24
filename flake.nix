{
  description = "Scribd downloader: save Scribd documents as PDF, TXT or DOCX";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/04906337b6d53e8bb0eaf0470ae9f070a4d4eb55";

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      eachSystem = nixpkgs.lib.genAttrs systems;

      mkPackage =
        system:
        let
          pkgs = import nixpkgs { inherit system; };
          python = pkgs.python3.withPackages (ps: [
            ps.selenium
            ps.pypdf
            ps.python-docx
            ps.pillow
            ps.pytest
          ]);
          runtimeDeps = [
            pkgs.chromium
            pkgs.chromedriver
          ];
        in
        pkgs.stdenvNoCC.mkDerivation {
          pname = "scribd-downloader";
          version = "0.1.0";
          src = self;
          nativeBuildInputs = [ pkgs.makeWrapper ];
          nativeCheckInputs = [ python ];
          doCheck = true;
          checkPhase = ''
            runHook preCheck
            python -m pytest -q
            runHook postCheck
          '';
          installPhase = ''
            runHook preInstall
            mkdir -p $out/share/scribd-downloader
            cp scribd-downloader.py README.md requirements.txt $out/share/scribd-downloader/
            cp -r extension tests assets $out/share/scribd-downloader/
            makeWrapper ${python}/bin/python $out/bin/scribd-downloader \
              --add-flags $out/share/scribd-downloader/scribd-downloader.py \
              --prefix PATH : ${pkgs.lib.makeBinPath runtimeDeps}
            runHook postInstall
          '';
          meta = {
            description = "Download Scribd documents and presentations as PDF, TXT or DOCX";
            mainProgram = "scribd-downloader";
            platforms = systems;
            license = pkgs.lib.licenses.mit;
          };
        };
    in
    {
      packages = eachSystem (system: {
        default = mkPackage system;
      });

      apps = eachSystem (system: {
        default = {
          type = "app";
          program = "${self.packages.${system}.default}/bin/scribd-downloader";
        };
      });

      devShells = eachSystem (
        system:
        let
          pkgs = import nixpkgs { inherit system; };
          python = pkgs.python3.withPackages (ps: [
            ps.selenium
            ps.pypdf
            ps.python-docx
            ps.pillow
            ps.pytest
          ]);
        in
        {
          default = pkgs.mkShell {
            packages = [
              python
              pkgs.chromium
              pkgs.chromedriver
            ];
          };
        }
      );

      checks = eachSystem (system: {
        package = self.packages.${system}.default;
      });

      hydraJobs.package = eachSystem (system: self.checks.${system}.package);
    };
}
