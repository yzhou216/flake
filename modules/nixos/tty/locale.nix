{ lib, ... }:
{
  # Internationalisation properties
  i18n = {
    defaultLocale = "en_US.UTF-8";
    extraLocaleSettings =
      lib.genAttrs [
        "LC_ADDRESS"
        "LC_IDENTIFICATION"
        "LC_MEASUREMENT"
        "LC_MONETARY"
        "LC_NAME"
        "LC_NUMERIC"
        "LC_PAPER"
        "LC_TELEPHONE"
      ] (_: "en_US.UTF-8")
      // {
        # English names with ISO 8601 dates and a 24-hour clock
        LC_TIME = "en_SE.UTF-8";
      };
  };

  services.automatic-timezoned.enable = true;

  # For the polkit rule that lets automatic-timezoned set the time zone
  security.polkit.enable = true;
}
