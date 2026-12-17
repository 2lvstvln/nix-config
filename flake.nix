{
  description = "nixos + home manager: dwm, liquid glass rice";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    silentSDDM = {
      url = "github:uiriansan/SilentSDDM";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      silentSDDM,
      ...
    }:
    let
      vars = rec {
        system = "x86_64-linux";
        hostname = "schizophrenic";
        username = "xicseism";
        home = "/home/${username}";
        repo = "${home}/nix-config";
        # relative to home, every entry becomes its own vault
        vaults = [
          "Notes"
        ];
        # no extension, dwm and firefox try .jpg and .png
        wallpaper = "${home}/Pictures/wallpaper/wallpaper4";
        keep = "--keep 3 --keep-since 7d";
      };

      theme = import ./theme.nix;
      pkgs = nixpkgs.legacyPackages.${vars.system};
    in
    {
      nixosConfigurations.${vars.hostname} = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit vars theme; };

        modules = [
          ./hosts/${vars.hostname}
          silentSDDM.nixosModules.default
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "bak";
              extraSpecialArgs = { inherit vars theme; };
              users.${vars.username} = import ./home;
            };
          }
        ];
      };

      formatter.${vars.system} = pkgs.nixfmt;

      devShells.${vars.system}.default = pkgs.mkShell {
        packages = with pkgs; [
          nixfmt
          nixd
          statix
          deadnix
          stylua
          lua-language-server
        ];
      };
    };
}
