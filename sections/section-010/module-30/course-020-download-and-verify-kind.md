# Download And Verify kind

kind is a single program, released on GitHub as one file per operating system and processor. You download it, check it, and copy it to a folder on your `PATH`. Every step matters: a binary from the internet runs with your rights, so you must be sure it is the file the kind authors published.

![Diagram: download kind-linux-amd64, download its .sha256sum file, compare them with sha256sum -c, and install the file to /usr/local/bin only when the result is OK; when it says FAILED, delete the file and download again](images/install-check.svg)

## Check the machine

Open the terminal of your playground. Docker Engine runs, and `student` can use it without `sudo`:

```sh
docker info --format '{{.ServerVersion}}'
```

```text
29.10.1
```

kind releases one binary per processor. Ask Ubuntu which one your machine has:

```sh
dpkg --print-architecture
```

```text
amd64
```

On an ARM machine, such as a Mac with Apple silicon, the answer is `arm64`. Use your own answer wherever this page says `amd64`.

## Download the binary and its checksum

This course uses kind v0.31.0. Download the binary and the checksum file that the release publishes next to it:

```sh
curl -fsSLO https://github.com/kubernetes-sigs/kind/releases/download/v0.31.0/kind-linux-amd64
curl -fsSLO https://github.com/kubernetes-sigs/kind/releases/download/v0.31.0/kind-linux-amd64.sha256sum
```

`-f` makes `curl` fail on an HTTP error instead of saving the error page, `-sS` hides the progress bar but keeps errors, `-L` follows GitHub's redirect to the download server, and `-O` saves the file under its own name.

## Verify the checksum

A SHA-256 checksum is a fingerprint of a file: 64 hex characters that change completely when a single byte changes. Look at the checksum file:

```sh
cat kind-linux-amd64.sha256sum
```

```text
eb244cbafcc157dff60cf68693c14c9a75c4e6e6fedaf9cd71c58117cb93e3fa  kind-linux-amd64
```

`sha256sum -c` reads such a file, computes the fingerprint of the named file and compares the two:

```sh
sha256sum -c kind-linux-amd64.sha256sum
```

```text
kind-linux-amd64: OK
```

`OK` means the file is intact. If it says `FAILED`, the download is broken or changed: delete the file and download it again. Never install a file that failed.

The checksum file comes from the same place as the binary, so it proves the download is complete and unchanged on the way. To be sure it is the release you meant, also compare it with a value from a source you trust. For kind v0.31.0, the published values are:

| File | SHA-256 |
|------|---------|
| `kind-linux-amd64` | `eb244cbafcc157dff60cf68693c14c9a75c4e6e6fedaf9cd71c58117cb93e3fa` |
| `kind-linux-arm64` | `8e1014e87c34901cc422a1445866835d1e666f2a61301c27e722bdeab5a1f7e4` |

## Install it

Programs that every user of the machine may run, but that do not come from a package, go to `/usr/local/bin`. That folder belongs to `root`, so you need `sudo`. `install` copies the file and sets its mode in one step; `0755` lets everyone read and run it:

```sh
sudo install -m 0755 kind-linux-amd64 /usr/local/bin/kind
rm kind-linux-amd64 kind-linux-amd64.sha256sum
```

`/usr/local/bin` is on the `PATH`, so the shell finds `kind` by name:

```sh
command -v kind
kind version | cut -d' ' -f1,2
```

```text
/usr/local/bin/kind
kind v0.31.0
```

The full output of `kind version` also names the Go version kind was built with and the platform. `cut` keeps the first two words.

The next part uses kind to create a cluster.

## Common pitfalls

> [!WARNING]
> - `curl` without `-L` saves GitHub's short redirect page, not the binary, and the checksum fails.
> - The binary must match the processor. An `arm64` binary on an `amd64` machine fails with `cannot execute binary file: Exec format error`.
> - `sha256sum -c` looks for the file name inside the checksum file. Rename the binary before the check, and it reports `No such file or directory`.
