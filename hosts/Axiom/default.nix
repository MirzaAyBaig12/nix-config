# HP Pavilion x360. All the shit that only makes sense on this exact laptop lives here.
{ ... }:

{
  imports = [
    ./boot.nix
    ./hardware-configuration.nix
    ./disks.nix
  ];

  networking.hostName = "Axiom";

  home-manager.users.ayaan_mirza.imports = [ ./display.nix ];

  # DMA hardening, intel only. amd would want its own shit here
  boot.kernelParams = [
    "intel_iommu=on"
    "iommu=pt"
  ];

  # careful as fuck: this wipes key slot 1, and p6 is only the LUKS partition on THIS drive
  environment.shellAliases.enroll-tpm = "sudo systemd-cryptenroll --wipe-slot=1 /dev/nvme0n1p6 && sudo systemd-cryptenroll --tpm2-device=auto /dev/nvme0n1p6";
}
