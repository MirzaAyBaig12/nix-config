# browser overrides.
{ inputs, config, ... }:

final: prev: {
  ungoogled-chromium =
    config.home-manager.users.ayaan_mirza.programs.ungoogled-chromium.extensions.wrapped;

  helium = inputs.helium.packages.${prev.stdenv.hostPlatform.system}.default;
}
