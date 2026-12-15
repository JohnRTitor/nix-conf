{
  selfPkgs,
  config,
  ...
}:
{
  qt.enable = true;

  qt.style.name = "kvantum";
  qt.kvantum.enable = true;
  qt.kvantum.settings.General.theme = "BonaFides-Rounded-Kvantum";
  qt.kvantum.themes = [
    (selfPkgs.bonafides-rounded-kvantum-customised.override {
      colors = config.stylix.base16Scheme;
    })
  ];
}
