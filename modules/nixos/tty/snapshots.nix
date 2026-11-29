{
  services.snapper.configs.home = {
    SUBVOLUME = "/home/yiyu";
    FSTYPE = "bcachefs";
    ALLOW_USERS = [ "yiyu" ];
    TIMELINE_CREATE = true;
    TIMELINE_CLEANUP = true;

    # Keep one day of hourly and three days of daily snapshots
    TIMELINE_LIMIT_HOURLY = 24;
    TIMELINE_LIMIT_DAILY = 3;
    TIMELINE_LIMIT_MONTHLY = 0;
    TIMELINE_LIMIT_YEARLY = 0;
  };
}
