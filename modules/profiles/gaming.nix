{
  config,
  pkgs,
  lib,
  ...
}:
let
  # PRIME offload (hybrid laptop GPU): run games on the NVIDIA dGPU
  useOffload = config.hardware.nvidia.prime.offload.enable;

  pkgs-9-4 =
    import
      (fetchTarball {
        url = "https://github.com/NixOS/nixpkgs/archive/346dd96ad74dc4457a9db9de4f4f57dab2e5731d.tar.gz";
        sha256 = "1f29niwab1n3xmwp5zss0b03wzyzr1nslzx2d3aiz7pvyxrimyzd";
      })
      {
        system = pkgs.stdenv.hostPlatform.system;
        config.allowUnfree = true;
      };

  nvidiaOffload =
    pkg:
    pkgs.symlinkJoin {
      name = "${pkg.name or "package"}-nvidia-offload";
      paths = [ pkg ];
      nativeBuildInputs = [ pkgs.makeBinaryWrapper ];
      postBuild = ''
        if [ -d "$out/bin" ]; then
          for file in "$out"/bin/*; do
            if [ -L "$file" ]; then
              target="$(readlink -f "$file")"
              rm "$file"
              makeWrapper "$target" "$file" \
                --set __NV_PRIME_RENDER_OFFLOAD 1 \
                --set __NV_PRIME_RENDER_OFFLOAD_PROVIDER NVIDIA-G0 \
                --set __GLX_VENDOR_LIBRARY_NAME nvidia \
                --set __VK_LAYER_NV_optimus NVIDIA_only
            fi
          done
        fi

        if [ -d "$out/share/applications" ]; then
          rm -rf "$out/share/applications"
          mkdir -p "$out/share/applications"
          for desktop in ${pkg}/share/applications/*.desktop; do
            if [ -f "$desktop" ]; then
              sed -E "s|^Exec=(\S*/)?(\S+)|Exec=$out/bin/\2|" "$desktop" > "$out/share/applications/$(basename "$desktop")"
              if ! grep -q "PrefersNonDefaultGPU" "$out/share/applications/$(basename "$desktop")"; then
                echo "PrefersNonDefaultGPU=true" >> "$out/share/applications/$(basename "$desktop")"
              fi
              if ! grep -q "X-KDE-RunOnDiscreteGpu" "$out/share/applications/$(basename "$desktop")"; then
                echo "X-KDE-RunOnDiscreteGpu=true" >> "$out/share/applications/$(basename "$desktop")"
              fi
            fi
          done
        fi
      '';
    };

  wrapIfOffload = pkg: if useOffload then nvidiaOffload pkg else pkg;
in
{
  programs = {
    steam = {
      enable = true;
      extraCompatPackages = [
        pkgs.proton-ge-bin
      ];
      package =
        if useOffload then
          pkgs.steam.override {
            extraEnv = {
              __NV_PRIME_RENDER_OFFLOAD = "1";
              __NV_PRIME_RENDER_OFFLOAD_PROVIDER = "NVIDIA-G0";
              __GLX_VENDOR_LIBRARY_NAME = "nvidia";
              __VK_LAYER_NV_optimus = "NVIDIA_only";
            };
          }
        else
          pkgs.steam;
    };

    gamemode.enable = true;

    gamescope = {
      enable = true;
      capSysNice = false;
    };
  };

  environment.sessionVariables = lib.mkIf useOffload {
    GAMEMODERUNEXEC = "nvidia-offload";
  };

  environment.systemPackages = with pkgs; [
    mangohud
    # Minecraft 26.3+ crée sa fenêtre via SDL (LWJGL 3.4.3), qui charge libwayland à l'exécution
    (wrapIfOffload (
      pkgs-9-4.prismlauncher.override {
        additionalLibs = with pkgs-9-4; [
          wayland
          libxkbcommon
        ];
      }
    ))
    (wrapIfOffload lutris)
    (wrapIfOffload heroic)
    (wrapIfOffload supertuxkart)
    (wrapIfOffload ryubing)
  ];

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      vulkan-loader
      vulkan-tools
    ];
    extraPackages32 = with pkgs.pkgsi686Linux; [
      vulkan-loader
    ];
  };
}
