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
    hermes-agent.url = "github:NousResearch/hermes-agent";
    # t3code 0.1.15 from NixOS/nixpkgs#589125; drop once it reaches nixos-unstable.
    t3code-pkg = {
      url = "github:iamanaws/nixpkgs/d5dbc9d8807103bc1d83c841aeb565c49675d7d6";
      flake = false;
    };
  };

  outputs = { nixpkgs, home-manager, disko, hermes-agent, t3code-pkg, ... }:
    let
      system = "x86_64-linux";

      overlays = [
        (final: prev: {
          t3code = final.callPackage "${t3code-pkg}/pkgs/by-name/t3/t3code/package.nix" { };
          # T3 Code 0.1.15 needs agy >=1.5.22; drop once nixpkgs reaches it.
          antigravity-cli = prev.antigravity-cli.overrideAttrs (old: {
            passthru = old.passthru // {
              sources = {
                version = "1.5.27";
                platforms.x86_64-linux.glibc = {
                  url = "https://storage.googleapis.com/antigravity-public/antigravity-cli/1.5.27-6126849739325440/linux-x64/cli_linux_x64.tar.gz";
                  hash = "sha512-EOS2gcOI4CDVbyXgfBg41d7iojpXss02vDVMAqWNIStsvDsLfnE8is1pesHnQxervWCu67Y1GuIcOhWMfs74vg==";
                };
              };
            };
          });
          # GPT-6.3 Astra needs codex >=0.177.3; drop once nixpkgs reaches it.
          codex = final.stdenvNoCC.mkDerivation {
            pname = "codex";
            version = "0.177.4";
            src = final.fetchurl {
              url = "https://github.com/openai/codex/releases/download/rust-v0.177.4/codex-package-x86_64-unknown-linux-musl.tar.gz";
              hash = "sha256-VyPFHHFTLtSxT4QqE3ixZi7IkxZGE/Y5qmGmvbEySOk=";
            };
            dontUnpack = true;
            dontBuild = true;
            dontFixup = true;
            installPhase = ''
              mkdir -p $out
              tar -xzf $src -C $out
            '';
            meta.mainProgram = "codex";
          };
        })
      ];

      # Named rather than allowUnfree, so a second one cannot arrive unseen.
      agentPkgs = import nixpkgs {
        inherit system;
        overlays = overlays ++ [
          (final: prev: {
            hermes-agent = hermes-agent.packages.${system}.messaging.override {
              extraDependencyGroups = [ "anthropic" ];
              version = (fromTOML (builtins.readFile "${hermes-agent}/pyproject.toml")).project.version;
            };
          })
        ];
        config.allowUnfreePredicate =
          p: builtins.elem (nixpkgs.lib.getName p) [ "antigravity-cli" "claude-code" ];
      };

      laptopNixpkgs = {
        inherit overlays;
        config.allowUnfreePackages = [ "slack" ];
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
          pkgs = import nixpkgs (laptopNixpkgs // { inherit system; });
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
            { nixpkgs = laptopNixpkgs; }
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
