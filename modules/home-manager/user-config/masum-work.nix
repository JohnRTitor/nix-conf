{ ... }:
{
  imports = [
    ../common
  ];

  home.shellAliases = {
    read-notes = "bat ~/Dev-Environment/notes.txt";
    write-notes = "nano ~/Dev-Environment/notes.txt";
  };
}
