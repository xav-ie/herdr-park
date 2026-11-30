{
  description = "herdr-park: park herdr panes to free memory and wake them later";

  outputs = _: {
    overlays.default = final: _prev: {
      herdr-park = final.callPackage ./default.nix { };
    };
  };
}
