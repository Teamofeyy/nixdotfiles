{config, ...}: {
  sops = {
    defaultSopsFile = ./secrets.yaml;
    age.sshKeyPaths = ["${config.home.homeDirectory}/.ssh/tim"];
    secrets."vi/api-key" = {};
  };

  programs.pi.coding-agent.environment.VI_API_KEY.file = config.sops.secrets."vi/api-key".path;
}
