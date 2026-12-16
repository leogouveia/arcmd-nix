{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  wrapGAppsHook4,
  makeDesktopItem,
  copyDesktopItems,
  gtk4,
  glib,
  cairo,
  poppler,
  pango,
  fontconfig,
  freetype,
  libGL,
  libxkbcommon,
  wayland,
}:

let
  version = "0.9.4";

  runtimeLibs = [
    gtk4
    glib
    cairo
    poppler
    pango
    fontconfig
    freetype
    libGL
    libxkbcommon
    wayland
  ];
in
stdenv.mkDerivation {
  pname = "arcmd";
  inherit version;

  src = fetchurl {
    url = "https://github.com/Ciao1019/ArcMD/releases/download/v${version}/arcmd-${version}-linux-amd64.tar.gz";
    hash = "sha256-cU8rooR3f8baxBFBu4R6JcTsczHaTkkHlU2pjWFynIw=";
  };

  sourceRoot = ".";

  nativeBuildInputs = [
    autoPatchelfHook
    wrapGAppsHook4
    copyDesktopItems
  ];

  buildInputs = runtimeLibs;

  dontBuild = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin

    binary=$(find . -type f -name arcmd -print -quit)
    install -Dm755 "$binary" $out/bin/arcmd

    runHook postInstall
  '';

  preFixup = ''
    gappsWrapperArgs+=(
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath runtimeLibs}"
    )
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "arcmd";
      desktopName = "ArcMD";
      exec = "arcmd %F";
      icon = "accessories-text-editor";
      categories = [
        "Office"
        "TextEditor"
      ];
      mimeTypes = [ "text/markdown" ];
    })
  ];

  meta = {
    description = "Native Markdown editor inspired by Arc";
    homepage = "https://github.com/Ciao1019/ArcMD";
    license = lib.licenses.mit;
    platforms = [ "x86_64-linux" ];
    mainProgram = "arcmd";
  };
}
