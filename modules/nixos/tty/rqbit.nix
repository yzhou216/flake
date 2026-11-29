{
  # BitTorrent daemon with an HTTP API and web UI on localhost:3030
  services.rqbit = {
    enable = true;
    user = "yiyu";
    group = "users";
    downloadDir = "/home/yiyu/Downloads";
  };

  # Download directory of rqbit, which must exist before it starts
  systemd.tmpfiles.settings."10-rqbit"."/home/yiyu/Downloads".d = {
    user = "yiyu";
    group = "users";
    mode = "0755";
  };
}
