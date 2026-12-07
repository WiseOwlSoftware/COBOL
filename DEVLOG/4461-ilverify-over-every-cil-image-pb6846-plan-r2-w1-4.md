## Entry 4461 — 2026-12-06 16:56 PST — ILVerify over every CIL image (PB6846, plan r2 W1-4)

Added `Microsoft.ILVerification` 11.0.0 (central props, Unit test project) and `IlVerifier`: a resolver over the compile's reference
set (framework reference assemblies plus the runtime) with `System.Runtime` as the system module. `CilIlVerifyTests` verifies every
writer-differential fixture through each writer, every accepted witness through srm and cecil, a lowered program through both, and the
C# back end's image of every witness as the reference.

What the re-probe showed. The first run reported 26 failing cases; every `Missing method` and `ref 'string'` finding was the
resolver handing the verifier a second reader of an assembly it already held (the verifier builds one type-system module per
reader, so two readers give two unequal `System.Object`s). One reader per assembly removed all of them. What remained was the same on
the Roslyn image: `ldsflda` of a readonly profile passed as an `in` argument (InitOnly) and the native-int zero stored to a pinned
local to unpin it. Both are tagged only on a site of the exact shape (review R1: an opcode and an error code alone hid an integer
stored into any local and a write through the address of a readonly field); every other finding fails the test.
The Cecil and SRM images carry no untagged finding today, so no defect lead comes from this package.

Review R1 also found why a planted head instruction made the dispatcher's later InitOnly findings vanish: ILVerify never verifies
the blocks reached only through a block that reported a finding, tagged or not. An image with a tagged site is verified a second time
as a byte-patched copy in which no tagged site is a finding, so a tagged site hides nothing behind it.

Self-review: planted defects (a stack underflow, a `stsfld` to an initonly field, an unresolvable reference) show the verifier and
the tag boundary fail where they should. The census (W1-5) reuses `IlVerifier.Verify`.

