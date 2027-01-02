[
  (self: super: {
    microsoft-gsl = super.microsoft-gsl.overrideAttrs (oldAttrs: {
      doCheck = false;
      cmakeFlags = (oldAttrs.cmakeFlags or [ ]) ++ [
        "-DGSL_TEST=OFF"
      ];
    });

    qemu_riscv_mini = super.qemu.overrideAttrs (oldAttrs: {
      configureFlags = (oldAttrs.configureFlags or [ ]) ++ [
        "--target-list=riscv64-softmmu"
        "--disable-gtk"
        "--disable-sdl"
        "--disable-alsa"
        "--disable-jack"
        "--disable-usb-redir"
        "--disable-vnc"
        "--disable-spice"
        "--disable-smartcard"
      ];
      postInstall = oldAttrs.postInstall + ''
        rm -f $out/bin/qemu-kvm
      '';
    });


    gitstatus = super.gitstatus.overrideAttrs (oldAttrs: {
      buildInputs = map (p:
        if (p.pname or "") == "romkatv_libgit2" || (builtins.match ".*romkatv_libgit2.*" (p.name or "")) != null
        then p.overrideAttrs (libOld: {
          postPatch = (libOld.postPatch or "") + ''
            substituteInPlace src/config_file.c \
              --replace-fail "__atomic_store(&entry->payload, &entries, __ATOMIC_RELAXED);" \
                             "__atomic_store(&entry->payload, (void **)&entries, __ATOMIC_RELAXED);"
          '';
        })
        else p
      ) (oldAttrs.buildInputs or [ ]);
    });

    libsepol = super.libsepol.overrideAttrs (oldAttrs: {
      preConfigure = ''
      '';
    });
  })
]
