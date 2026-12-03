_: {
  nixpkgs.overlays = [
    (final: prev: {
      throttled = prev.throttled.overrideAttrs (oldAttrs: {
        pythonPath = oldAttrs.pythonPath ++ [ final.python3Packages.dbus-next ];
      });
      haskellPackages = prev.haskellPackages.override {
        overrides = hfinal: hprev: {
          pdftotext = prev.haskell.lib.doJailbreak (prev.haskell.lib.dontCheck hprev.pdftotext);
        };
      };
      pywal16 = prev.pywal16.overrideAttrs (oldAttrs: {
        makeWrapperArgs = [
          "--prefix"
          "PATH"
          ":"
          (final.lib.makeBinPath (
            [ final.imagemagick ] ++ final.lib.optional (oldAttrs.withColorz or false) final.colorz
          ))
        ];
      });
      pywal = final.pywal16;
      # nixpkgs' localsend wrapper sets LD_LIBRARY_PATH to a quoted zlib path and a
      # literal "$out/app/localsend/lib", so libz.so.1 is never found. Re-wrap with
      # correct paths (no rebuild of the Flutter app needed).
      localsend = final.symlinkJoin {
        name = "localsend-${prev.localsend.version}";
        paths = [ prev.localsend ];
        nativeBuildInputs = [ final.makeWrapper ];
        postBuild = ''
          rm $out/bin/localsend_app
          makeWrapper ${prev.localsend}/bin/localsend_app $out/bin/localsend_app \
            --prefix LD_LIBRARY_PATH : ${final.lib.makeLibraryPath [ final.zlib ]}:${prev.localsend}/app/localsend/lib
        '';
        inherit (prev.localsend) meta version;
      };
    })
  ];
  # This is the "Magic Fix" for Flake/Home-Manager users
  # It forces the entire system to use the pkgs we just overlaid
  nixpkgs.config.allowBroken = true;
}
