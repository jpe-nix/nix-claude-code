# A throwaway home-manager configuration with this flake's module applied,
# shared by the activation checks and the checks that read the evaluated config.
{
  inputs,
  self,
  pkgs,
}:
extraModule:
inputs.home-manager.lib.homeManagerConfiguration {
  inherit pkgs;
  modules = [
    self.homeModules.default
    {
      home = {
        username = "ci-tester";
        homeDirectory = "/tmp/ci-tester-home";
        stateVersion = "25.11";
      };
    }
    extraModule
  ];
}
