{
  # User account
  users.users.yiyu = {
    isNormalUser = true;
    description = "Yiyu Zhou";
    extraGroups = [
      "wheel"
      "video"
      "podman"
    ];

    # mkpasswd -m sha-512 <the_most_secure_password>
    hashedPassword = "$6$yM8t/1VCAl66Y7XD$dmvt7Xq6iGLU3uJ9lcpUvr/7PZxt7IzYsoZbm4s42pejndU4IAMW4YbP4JcQK5KxI5DzSwLjPFCYY/OETznnO1";
  };

  security = {
    # Use sudo-rs and doas instead of sudo
    sudo-rs = {
      enable = true;
      extraConfig = ''
        Defaults !pwfeedback
      '';
    };

    doas = {
      enable = true;
      extraRules = [
        {
          groups = [ "wheel" ];
          keepEnv = true;
          persist = true;
        }
      ];
    };
  };
}
