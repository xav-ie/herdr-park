{
  lib,
  stdenvNoCC,
  python3,
}:
stdenvNoCC.mkDerivation {
  pname = "herdr-park";
  version = (lib.importTOML ./herdr-plugin.toml).version;

  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [
      ./herdr-park
      ./herdr-plugin.toml
    ];
  };

  nativeBuildInputs = [ python3 ];
  buildInputs = [ python3 ];

  installPhase = ''
    root="$out/share/herdr-park"
    install -Dm755 herdr-park "$root/herdr-park"
    install -Dm644 herdr-plugin.toml "$root/herdr-plugin.toml"
    install -d "$out/bin" "$out/share/zsh/site-functions"
    ln -s "$root/herdr-park" "$out/bin/herdr-park"
    python3 herdr-park completion zsh > "$out/share/zsh/site-functions/_herdr-park"
    python3 herdr-park completion nu > "$root/herdr-park-completions.nu"
  '';

  passthru.pluginRoot = "share/herdr-park";

  meta = {
    description = "Park herdr panes to free memory and wake them later";
    homepage = "https://github.com/xav-ie/herdr-park";
    license = lib.licenses.mit;
    mainProgram = "herdr-park";
    platforms = lib.platforms.unix;
  };
}
