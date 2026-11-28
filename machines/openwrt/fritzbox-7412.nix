# OpenWrt Image Builder configuration of the AVM FRITZ!Box 7412
{ pkgs, profiles }:
profiles.identifyProfile "avm_fritz7412"
// {
  # Packages to include in the image instead of installing them later
  packages = [ "tcpdump" ];

  disabledServices = [ "dnsmasq" ];

  /*
    Files to include in the image.  UCI configuration is set with a
    uci-defaults script, as the OpenWrt Image Builder documentation
    recommends.
  */
  files = pkgs.runCommand "image-files" { } ''
    mkdir -p $out/etc/uci-defaults
    cat > $out/etc/uci-defaults/99-custom <<EOF
    uci -q batch << EOI
    set system.@system[0].hostname='testap'
    commit
    EOI
    EOF
  '';
}
