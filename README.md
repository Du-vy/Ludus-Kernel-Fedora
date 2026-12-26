# Ludus-Kernel-Fedora

Fedora 45 (RPM) build of the Ludus kernel, based on [Linux-TKG](https://github.com/Frogging-Family/linux-tkg).

The kernel is built inside a `fedora:45` container with Fedora 45's Clang/LLVM toolchain (LLVM 23), using the BORE scheduler, thin LTO, BBR and BTF. It produces installable `kernel` and `kernel-devel` RPM packages for the same CPU optimizations as [Ludus-Kernel](https://github.com/LudusOS/Ludus-Kernel) (`x86-64` through `znver5` / `pantherlake`).

## Workflows

- **`Kernel-Watcher.yml`**: checks kernel.org every 3 hours for the latest non-EOL stable kernel and dispatches the build variants.
- **`Linux-Ludus-Bore-LLVM-BBR.yml`**: builds RPMs for the requested `kernel_version`, `cpu_opt`, `cpusched` and `modules_strategy` (`modprobed`, `diet` or `full`), uploads them as artifacts and attaches them to a GitHub Release.

## Output packages

- `kernel-<version>.rpm`
- `kernel-devel-<version>.rpm`

`kernel-headers` is intentionally excluded from the release to avoid conflicting with Fedora's own `kernel-headers` package.

Install with:

```shell
sudo dnf install ./kernel-<version>.rpm ./kernel-devel-<version>.rpm
```

## Notes

- The packages are unsigned. If Secure Boot is enabled, you must sign the kernel/modules yourself or disable Secure Boot to boot this kernel.
- The default cmdline (configurable through the workflow input) applies `mitigations=off` and the usual gaming-oriented performance flags. Review it if security matters for your setup.
- To move to another Fedora release, update `FEDORA_IMAGE` in `.github/workflows/Linux-Ludus-Bore-LLVM-BBR.yml` (e.g. `fedora:46`).
