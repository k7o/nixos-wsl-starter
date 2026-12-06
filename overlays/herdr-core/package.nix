# Package the official prebuilt herdr-core release (the `hc` CLI) instead of
# piping releases.herdr.dev/core/install.sh into sh. Upstream ships a
# statically linked x86_64 ELF in a tarball — no PT_INTERP and no DT_NEEDED
# entries — so there is nothing to autoPatchelf and the binary runs directly
# inside the build sandbox.
#
# Upstream's install.sh installs `herdr-core` and, only when no `hc` exists,
# a `hc` symlink beside it; the package always provides both names.
#
# `hc update` cannot work against the immutable store (its `update` subcommand
# replaces the running binary); upgrades go through
# `just update-overlay herdr-core`.
{
  lib,
  stdenvNoCC,
  fetchurl,
  versionCheckHook,
}:
let
  versions = builtins.fromJSON (builtins.readFile ./versions.json);
  pname = "herdr-core";
  version = versions.version;
in
stdenvNoCC.mkDerivation (finalAttrs: {
  inherit pname version;

  # The updater tracks the linux-x86_64 target from
  # https://releases.herdr.dev/core/latest.json; other targets need their own
  # version fields before they can be added here.
  src = fetchurl {
    url = "https://releases.herdr.dev/core/${finalAttrs.version}/herdr-core-linux-x86_64.tar.gz";
    sha256 = versions.sha256;
  };

  nativeBuildInputs = [ versionCheckHook ];

  dontBuild = true;
  doInstallCheck = true;

  # The tarball extracts herdr-core, LICENSE and THIRD-PARTY-NOTICES without a
  # wrapping directory.
  sourceRoot = ".";

  installPhase = ''
    runHook preInstall

    install -Dm755 herdr-core $out/bin/herdr-core
    ln -s herdr-core $out/bin/hc

    install -Dm644 LICENSE $out/share/doc/herdr-core/LICENSE
    install -Dm644 THIRD-PARTY-NOTICES $out/share/doc/herdr-core/THIRD-PARTY-NOTICES

    # `hc --skill` prints the same manual upstream installs for agents;
    # land it where nixpkgs' installAgentSkills convention looks.
    ${lib.optionalString (stdenvNoCC.buildPlatform.canExecute stdenvNoCC.hostPlatform) ''
      export HOME=$TMPDIR
      $out/bin/herdr-core --skill > herdr-core.skill.md
      install -Dm644 herdr-core.skill.md \
        $out/share/skills/herdr-core/herdr-core/SKILL.md
    ''}

    runHook postInstall
  '';

  meta = {
    description = "Herdr Core: run programs and coding agents in terminals that stay alive";
    homepage = "https://herdr.dev";
    changelog = "https://releases.herdr.dev/core/${finalAttrs.version}/manifest.json";
    license = lib.licenses.asl20;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    maintainers = with lib.maintainers; [ ];
    mainProgram = "herdr-core";
  };
})
