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

  # careful as fuck: wipes existing TPM2 LUKS slots on p6 (this machine's LUKS partition) then enrolls TPM2.
  # keep another LUKS passphrase slot as fallback.
  environment.shellAliases.enroll-tpm = "sudo sh -c 'systemd-cryptenroll --wipe-slot=tpm2 /dev/nvme0n1p6 || true; systemd-cryptenroll --tpm2-device=auto /dev/nvme0n1p6'";
}
