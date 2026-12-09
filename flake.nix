{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # t3code 0.1.15 from NixOS/nixpkgs#589125; drop once it reaches nixos-unstable.
    t3code-pkg = {
      url = "github:iamanaws/nixpkgs/d5dbc9d8807103bc1d83c841aeb565c49675d7d6";
      flake = false;
    };
  };

  outputs = { nixpkgs, home-manager, disko, t3code-pkg, ... }:
    let
      system = "x86_64-linux";

      overlays = [
        (final: _: {
          t3code = final.callPackage "${t3code-pkg}/pkgs/by-name/t3/t3code/package.nix" { };
        })
      ];

      # Named rather than allowUnfree, so a second one cannot arrive unseen.
      agentPkgs = import nixpkgs {
        inherit system overlays;
        config.allowUnfreePredicate =
          p: builtins.elem (nixpkgs.lib.getName p) [ "antigravity-cli" "claude-code" ];
      };

      laptopDotfiles = "/home/pycan/Documents/dotfiles";
      # Root's, readable by agent: root must never build from a clone agent can write.
      orenDotfiles = "/srv/dotfiles";

      homeOn = { user, module, dotfiles, target }: {
        home-manager = {
          useGlobalPkgs = true;
          useUserPackages = false;
          backupFileExtension = "hm-bak";
          extraSpecialArgs = {
            inherit dotfiles target;
            nixos = true;
          };
          users.${user} = import module;
        };
      };
    in
    {
      packages.${system}.disko = disko.packages.${system}.disko;

      homeConfigurations = {
        "pycan@t460s" = home-manager.lib.homeManagerConfiguration {
          pkgs = import nixpkgs { inherit system overlays; };
          extraSpecialArgs = {
            dotfiles = laptopDotfiles;
            target = "pycan@t460s";
            nixos = false;
          };
          modules = [ ./home/laptop.nix ];
        };
      };

      nixosConfigurations = nixpkgs.lib.genAttrs [ "t460s" "t14" ] (name:
        nixpkgs.lib.nixosSystem {
          inherit system;
          modules = [
            disko.nixosModules.disko
            home-manager.nixosModules.home-manager
            { nixpkgs.overlays = overlays; }
            ./nixos/${name}.nix
            (homeOn {
              user = "pycan";
              module = ./home/laptop.nix;
              dotfiles = laptopDotfiles;
              target = name;
            })
          ];
        }) // {
        oren = nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs.dotfiles = orenDotfiles;
          modules = [
            disko.nixosModules.disko
            home-manager.nixosModules.home-manager
            ./nixos/oren.nix
            { nixpkgs.pkgs = agentPkgs; }
            (homeOn {
              user = "agent";
              module = ./home/oren.nix;
              dotfiles = orenDotfiles;
              target = "oren";
            })
          ];
        };
      };
    };
}
