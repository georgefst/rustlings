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
      rustlingsCurrent = ''
        awk 'BEGIN{RS=""} NR==2' .rustlings-state.txt
      '';
    in
    {
      packages.default = craneLib.buildPackage {
        src = craneLib.cleanCargoSource ./.;
      };
      devShells.default = craneLib.devShell {
        packages = with pkgs; [
          rustlings
          (writeShellScriptBin "commit-begin" ''
            git commit -m "Start '$(${rustlingsCurrent})'"
          '')
          (writeShellScriptBin "commit-end" ''
            X=$(${rustlingsCurrent})
            git commit -m "Complete '$(${rustlingsCurrent})'"
          '')
        ];
      };
    });
}
