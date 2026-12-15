{ pkgs, self, ... }:
{
  _module.args.system = pkgs.stdenv.hostPlatform.system;
  _module.args.selfPkgs = self.packages.${pkgs.stdenv.hostPlatform.system};
}
