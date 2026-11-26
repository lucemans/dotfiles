{
  inputs,
  lib,
  config,
  ...
}: let
  servers = lib.mapAttrs (_: s: {timeout = 30000;} // s) config.agentRuntime.servers;
  local = lib.filterAttrs (_: s: s ? command) servers;
  bearers = lib.filterAttrs (_: s: s ? bearer) servers;
in {
  options.agentRuntime.servers = lib.mkOption {
    type = lib.types.attrsOf lib.types.attrs;
  };

  config = {
    perSystem = {pkgs, ...}: let
      system = pkgs.stdenv.hostPlatform.system;
    in {
      packages.mcp-servers = pkgs.symlinkJoin {
        name = "mcp-servers";
        paths = map (s: (s.from or inputs.self).packages.${system}.${s.command}) (lib.attrValues local);
      };
    };

    flake.nixosModules.tools = {
      config,
      pkgs,
      ...
    }: let
      system = pkgs.stdenv.hostPlatform.system;
      inherit (config.agentRuntime) toolsets;
    in {
      options.agentRuntime = {
        servers = lib.mkOption {
          type = lib.types.attrsOf lib.types.attrs;
          readOnly = true;
        };

        toolsets = lib.mkOption {
          type = lib.types.attrsOf (lib.types.submodule {
            options = {
              glyph = lib.mkOption {type = lib.types.str;};
              color = lib.mkOption {type = lib.types.str;};
              label = lib.mkOption {type = lib.types.str;};
              servers = lib.mkOption {
                type = lib.types.listOf lib.types.str;
                default = [];
              };
              packages = lib.mkOption {
                type = lib.types.listOf lib.types.package;
                default = [];
              };
              devices = lib.mkOption {
                type = lib.types.listOf lib.types.str;
                default = [];
              };
            };
          });
        };
      };

      config = {
        agentRuntime.servers =
          lib.mapAttrs (
            _: s: s // lib.optionalAttrs (s ? bearer) {bearer = config.sauce.secrets.${s.bearer}.path;}
          )
          servers;

        sauce.secrets = lib.mapAttrs' (_: s: lib.nameValuePair s.bearer {owner = "luc";}) bearers;

        agentRuntime.toolsets.all = let
          others = lib.attrValues (removeAttrs toolsets ["all"]);
        in {
          label = "Kitchen Sink";
          glyph = "";
          color = "255;121;198";
          servers = lib.attrNames servers;
          packages = lib.unique (lib.concatMap (t: t.packages) others);
          devices = lib.unique (lib.concatMap (t: t.devices) others);
        };

        assertions =
          [
            {
              assertion = toolsets ? base;
              message = "agentRuntime.toolsets needs a `base` toolset";
            }
            {
              assertion = lib.intersectAttrs toolsets servers == {};
              message = "agentRuntime.toolsets names collide with servers: ${toString (lib.attrNames (lib.intersectAttrs toolsets servers))}";
            }
          ]
          ++ lib.mapAttrsToList (name: t: {
            assertion = lib.all (s: servers ? ${s}) t.servers;
            message = "agentRuntime.toolsets.${name} names an unknown server";
          })
          toolsets;

        environment.systemPackages = [
          inputs.self.packages.${system}.mcp-servers
          inputs.self.packages.${system}.playwright-mcp-icon
          inputs.self.packages.${system}.playwright-mcp-desktop
          pkgs.playwright-driver
        ];
      };
    };
  };
}
