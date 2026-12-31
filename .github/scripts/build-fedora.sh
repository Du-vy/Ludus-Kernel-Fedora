#!/usr/bin/env bash
# Builds the Ludus kernel RPM packages inside the Fedora 45 container.
# Invoked by .github/workflows/Linux-Ludus-Bore-LLVM-BBR.yml via `docker run`,
# with the linux-tkg checkout as working directory and the workflow `_...`
# variables passed through --env-file.
set -euo pipefail

echo "=== Fedora build environment ==="
grep -E '^(PRETTY_NAME|VERSION_ID)=' /etc/os-release || true
uname -a

# Bootstrap tools needed to run install.sh and query the resulting RPMs.
# linux-tkg's install.sh installs its own (Fedora) dependency list afterwards.
dnf install -y sudo git gawk rpm

# The kernel build invokes the host `zstd` CLI to compress the image
# (CONFIG_KERNEL_ZSTD). linux-tkg's `dnf install ... zstd ...` does not upgrade
# an already-installed zstd, while its other dependencies can upgrade libzstd
# to a newer release. That leaves zstd/new-libzstd mismatched, which fails with
# "incorrect library version (expecting : ... ; actual : ...)". Upgrade both
# together so they always come from the same Fedora update.
dnf install -y zstd libzstd
dnf upgrade -y zstd libzstd
zstd --version

# The workspace is bind-mounted from the runner and may be owned by another UID.
git config --global --add safe.directory '*'

chmod +x install.sh

echo "=== Building kernel RPMs with linux-tkg (_distro=Fedora) ==="
# Answer all interactive prompts with their defaults, without failing the build
# on the SIGPIPE that `yes` gets when install.sh exits.
set +o pipefail
yes "" | ./install.sh install
set -o pipefail

RPM="$(find RPMS -maxdepth 1 -type f -name 'kernel-[0-9]*.rpm' ! -name 'kernel-headers*' -print -quit)"
if [[ -z "$RPM" ]]; then
  echo "ERROR: no kernel RPM found in $(pwd)/RPMS" >&2
  ls -la RPMS >&2 || true
  exit 1
fi

echo "Main kernel RPM: $RPM"
ls -lh RPMS
rpm -qp --qf '%{VERSION}-%{RELEASE}' "$RPM" > "$GITHUB_WORKSPACE/.kernel_rpm_version"
