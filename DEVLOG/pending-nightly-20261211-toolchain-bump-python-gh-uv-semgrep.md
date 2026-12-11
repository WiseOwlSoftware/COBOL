
The first merge-group run (48857573867) failed both Windows script self-test shards: the new manifest's cache key had
no cache (only main's push run saves one), so the jobs installed every tool, and `install-tool.sh` unpacked the .NET
SDK's zip with `unzip`, which the Windows runner image does not carry (kb/Work PB7013). The zip arm, which only
Windows reaches, now runs Windows' own tar (bsdtar, `$(cygpath -S)/tar.exe`), checked by installing gh 2.107.0
through it into a fresh directory, and by a new Windows-host case of `install-tool.sh --self-test` that installs a zip
built with that tar (the fake assets were tar.gz on every host, so no self-test reached the arm). The cloud copy of the
install block moves with it, so the cloud environment's setup script is pasted again.
