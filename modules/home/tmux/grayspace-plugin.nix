{
  lib,
  tmuxPlugins,
  ...
}:
{
  grayspace = tmuxPlugins.mkTmuxPlugin {
    pluginName = "grayspace";
    version = "unstable";
    src = lib.fileset.toSource {
      root = ./.;
      fileset = ./grayspace.tmux;
    };
  };
}
