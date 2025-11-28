{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    crane.url = "github:ipetkov/crane";
    flake-utils.url = "github:numtide/flake-utils";
  };
  outputs = { nixpkgs, crane, flake-utils, ... }: flake-utils.lib.eachDefaultSystem (system:
    let
      pkgs = nixpkgs.legacyPackages.${system};
      craneLib = crane.mkLib pkgs;
    in
    {
      packages.default = craneLib.buildPackage {
        src = craneLib.cleanCargoSource ./.;
      };
      devShells.default = craneLib.devShell {
        packages = with pkgs; [
          rustlings
          (writeShellScriptBin "rustlings-watch-and-commit" ''
            while inotifywait -e close .rustlings-state.txt
            do
              if [[ -n $(git diff .rustlings-state.txt) ]]
              then
                git add .
                git commit -m "Complete '$(cat .rustlings-state.txt | tail -n1)'"
              fi
            done
          '')
        ];
      };
    });
}
