{ pkgs, ... }:
{
  # Web GUI for LLM programming agents
  services.t3code = {
    enable = true;
    package = pkgs.t3code.override {
      enableClaude = true;
      enableOpencode = true;
    };
  };
}
