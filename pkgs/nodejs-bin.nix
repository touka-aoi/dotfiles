{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
}:
let
  version = "24.22.3";
  sources = {
    aarch64-darwin = {
      platform = "darwin-arm64";
      sha256 = "1d64136c8a43d648d1b3bad10797a4c995b1ca032d2bde8799de43b37f058fe5";
    };
    x86_64-darwin = {
      platform = "darwin-x64";
      sha256 = "4daeec962855c1a6e66cda398a25037319dc1bbd4a0939188b3547afbbfb6490";
    };
    x86_64-linux = {
      platform = "linux-x64";
      sha256 = "4f2b175a6d53a5c617a80dba2676238a0688cef28c6da4eba35c7d844e66fcfb";
    };
    aarch64-linux = {
      platform = "linux-arm64";
      sha256 = "6e51a2ada00f0011cc266f65d98922b403d7ad88f809ca2aa615a5fe1ce6e86c";
    };
  };
  source =
    sources.${stdenv.hostPlatform.system}
      or (throw "nodejs-bin: unsupported system ${stdenv.hostPlatform.system}");
in
stdenv.mkDerivation {
  pname = "nodejs-bin";
  inherit version;

  src = fetchurl {
    url = "https://nodejs.org/dist/v${version}/node-v${version}-${source.platform}.tar.xz";
    inherit (source) sha256;
  };

  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isLinux [ autoPatchelfHook ];
  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [ stdenv.cc.cc.lib ];

  dontStrip = true;
  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out
    cp -R bin include lib share $out/
    runHook postInstall
  '';

  meta = {
    description = "Prebuilt Node.js from nodejs.org";
    homepage = "https://nodejs.org";
    license = lib.licenses.mit;
    mainProgram = "node";
    platforms = builtins.attrNames sources;
  };
}
