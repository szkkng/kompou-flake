{
  lib,
  stdenvNoCC,
  fetchurl,
  _7zz,
  versionCheckHook,
  sources,
}:
let
  inherit (stdenvNoCC) hostPlatform;
  inherit (sources.${hostPlatform.system}) platform tag sha256;
  version = lib.removePrefix "v" tag;
  extension = if hostPlatform.isDarwin then "dmg" else "tar.gz";
  sourceRoot = "kompou-${version}-${platform}";
in
stdenvNoCC.mkDerivation {
  pname = "kompou";
  inherit version sourceRoot;

  src = fetchurl {
    url = "https://github.com/cocotone/kompou/releases/download/${tag}/${sourceRoot}.${extension}";
    inherit sha256;
  };

  nativeBuildInputs = lib.optional hostPlatform.isDarwin _7zz;
  dontBuild = true;
  dontFixup = true;

  installPhase = ''
    runHook preInstall
    # Kompou looks for esbuild next to its executable. Only expose kompou on PATH.
    install -Dm755 -t "$out/libexec" bin/kompou bin/esbuild
    mkdir -p "$out/bin"
    ln -s ../libexec/kompou "$out/bin/kompou"
    install -Dm644 LICENSE "$out/share/licenses/kompou/LICENSE"
    cp -R licenses "$out/share/licenses/kompou/"
    mkdir -p "$out/share/kompou"
    cp -R practices "$out/share/kompou/"
    runHook postInstall
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;
  postInstallCheck = ''
    "$out/bin/kompou" build examples/hello/installer.ts -o "$TMPDIR/hello.msi"
  '';

  meta = {
    description = "Build Windows and macOS installers from a single definition";
    homepage = "https://github.com/cocotone/kompou";
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "kompou";
    platforms = builtins.attrNames sources;
  };
}
