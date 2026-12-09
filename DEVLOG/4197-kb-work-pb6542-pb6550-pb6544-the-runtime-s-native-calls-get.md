## Entry 4197 — 2026-11-30 14:40 PST — kb/Work PB6542, PB6550, PB6544: the runtime's native calls get one home of source-generated bindings

Three R2 findings of the PB1754 architecture review on one root: the runtime declared its native calls in five files
(`HostFile` in `IO/FileSupport.cs`, `HostFileIdentity`, `OfdRegionLocks`, `WindowsByteRangeLocks`, `McsSocketDirectory`),
each a hand-marshalled `[DllImport]`, with `libc` `open` declared twice (two `O_RDONLY` constants) and the "Linux, 64-bit,
X64 or Arm64" predicate written twice (`OfdRegionLocks.AbiMatches`, `HostFileIdentity.LinuxAbi`); and the census proposed
deleting `OfdRegionLocks.Flock.Pid` as unread (R0-0197), which would have shrunk the struct `fcntl` copies back.

**Re-probe.** A runtime build at `AnalysisLevel=latest-all` on the base (f78e916275) reported CA5392 at 12 sites
(FileSupport.cs 772/775/778, HostFileIdentity.cs 45/100/103, McsSocketDirectory.cs 190, OfdRegionLocks.cs 62/65,
WindowsByteRangeLocks.cs 29/33/37) and CA2101 at 3 (the three `LPUTF8Str` strings): the notes' sites, and more of them
than PB6550 counted (it counted the sharing locks alone).

**The fix.** `src/WiseOwl.Cobol.Runtime/Interop/` holds every binding: `LibC` (open, close, fsync, fcntl, statx, geteuid;
UTF-8 strings; `SafeDirectories`, which on Unix only leaves the application directory out of the probe) and `Kernel32`
(LockFileEx, UnlockFileEx, GetFileType, GetFileInformationByHandleEx, CreateFileW; System32 only; `BOOL` returns stated),
all `[LibraryImport]`, so the marshalling is compiled and visible to the trimmer. `HostAbi.IsLinux64` is the one statement
of the process shape. `LibC.Flock` carries `Size = 32`, the native `struct flock`; the never-read `l_pid` has no field
(the size carries it), so the census has nothing to propose deleting and the layout cannot shrink. `Kernel32.Overlapped`
replaces `NativeOverlapped` (the source generator passes a by-ref struct unconverted only when its own assembly declares
it: SYSLIB1051 otherwise). The runtime takes `AllowUnsafeBlocks` for the generated stubs. Callers keep their policy
(what Unavailable, a refused sync or an unknown identity means); every old binding was deleted, no forwarder.

**Witness.** `NativeBindingHomeDriftTests`: every `[LibraryImport]` in `src/` is in the two Interop holders and no
`[DllImport]` remains; the shape is stated only in `HostAbi.cs`; `LibC.Flock` is 32 bytes with `l_type` 0, `l_whence` 2,
`l_start` 8, `l_len` 16. After the change the same `latest-all` build reports CA5392 0 and CA2101 0.
DESIGN-runtime-library 2.2 names the home.

