# patched flake inputs.
inputs:
inputs
// {
  # dux-gop: skip the broken Go tests.
  dux-gop = inputs.dux-gop // {
    packages = inputs.dux-gop.packages // {
      x86_64-linux = inputs.dux-gop.packages.x86_64-linux // {
        default = inputs.dux-gop.packages.x86_64-linux.default.overrideAttrs (old: {
          doCheck = false;
        });
      };
    };
  };
}
