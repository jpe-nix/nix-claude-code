{
  description = "Claude Code via nix-claude-code — minimal home-manager standalone";

  inputs = {
    pins.url = "github:jpe-nix/jpe-nix-inputs-pins?ref=v0";
    nixpkgs.follows = "pins/nixpkgs";

    home-manager = {
      follows = "pins/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-claude-code = {
      url = "github:jpe-nix/nix-claude-code?ref=v2";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      nix-claude-code,
      ...
    }:
    let
      system = "aarch64-darwin";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      homeConfigurations."you" = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        modules = [
          nix-claude-code.homeModules.default
          ./home.nix
        ];
      };
    };
}
