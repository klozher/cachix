{ config, lib, pkgs, inputs, ... }:
let
    cfg = config.klozher.obsidian;
in {
    options.klozher.obsidian = {
        enable = lib.mkEnableOption "Enable obsidian";
    };
    config = lib.mkIf cfg.enable {
        nixpkgs.overlays = [ inputs.obsidian-extensions.overlays.default ];
        home-manager.sharedModules = [({config, lib, pkgs, ...}: {
            home.persistence."/persist".directories = [
                ".config/obsidian"
            ];
            programs.obsidian = {
                enable = true;
                vaults."Documents/notes".enable = true;
                defaultSettings.app = {
                    legacyThirdPartyPlugins = true;
                    vimMode = true;
                };
                defaultSettings.hotkeys = {
                    "markdown:toggle-preview" = [];
                    "editor:delete-paragraph" = [];
                };
                defaultSettings.communityPlugins = [{
                    #pkg = pkgs.obsidianPlugins.remotely-save;
                    pkg = pkgs.obsidianPlugins.nutstore-sync;
                } {
                    pkg = pkgs.obsidianPlugins.advanced-ruby;
                }];
            };
            age.secrets.obsidian-remotely-save.path = "Documents/notes/.obsidian/plugins/remotely-save/data.json";
            age.secrets.obsidian-nutstore-sync.path = "Documents/notes/.obsidian/plugins/nutstore-sync/data.json";
        })];
    };
}

