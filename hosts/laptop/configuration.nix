# Laptop-specific configuration
{ config, pkgs, ... }:

{
  imports = [
    ../common.nix
    ./hardware-configuration.nix
  ];

  # Networking hostname
  networking.hostName = "laptop";

  # ThinkPad ABNT2 keyboards put the "/ ? °" key on the <RCTL> keycode instead
  # of <AB11>, so under plain br(abnt2) the key is dead. This variant is just
  # br(abnt2) with <RCTL> remapped to slash/question/degree/questiondown.
  services.xserver.xkb.variant = "thinkpad";

  # Auto-detect external monitors: udev triggers autorandr on hotplug, so
  # plugging/unplugging a monitor reconfigures the displays without manual
  # xrandr. With no saved profile matching, fall back to extending the
  # desktop horizontally across whatever is connected.
  # Save named setups with e.g. `autorandr --save docked` and they take
  # precedence over the fallback.
  services.autorandr = {
    enable = true;
    defaultTarget = "horizontal";
  };

  # Memory pressure: the machine has no disk swap (swapDevices = [ ]), so a
  # memory spike used to freeze it solid before the kernel OOM killer acted.
  # zram gives it a compressed in-RAM swap to absorb spikes (slow, not frozen),
  # and earlyoom kills the biggest offender while the desktop is still usable.
  zramSwap = {
    enable = true;
    memoryPercent = 50;
  };

  # Default thresholds (SIGTERM at <10% free RAM and <10% free swap, SIGKILL
  # at half that). --avoid matches the process name (comm, 15 chars max) and
  # only lowers the kill priority: an avoided process can still be killed if
  # it is by far the biggest. Covers the graphical session (gdm, Xorg,
  # xmonad), VS Code (all of its processes are named "code") and the Docker
  # daemons; processes inside containers are not covered.
  services.earlyoom = {
    enable = true;
    extraArgs = [
      "--avoid"
      "^(gdm.*|Xorg|X|xmonad.*|code|dockerd|containerd.*|docker-proxy)$"
    ];
  };

  # Laptop-specific configurations can be added here
  # For example: battery management, power profiles, etc.
}
