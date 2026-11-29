## An implementor setting the runtime cannot read stops the run, inside the activation boundary (PB5918)

**The defect.** `COBOL_COLLATION_CACHE` and `COBOL_COLLATION_CACHE_EVICTION` dropped a value they could not read and ran under the
default with no message (kb/Work PB5918, the sibling class of PB5839's clock pin). Re-probed on the base build (4d4dfa16a6): a DISPLAY
program run with `COBOL_COLLATION_CACHE=abc`, `=-5` or `COBOL_COLLATION_CACHE_EVICTION=lurr` printed `RAN`, exit 0.

**The sweep.** The same class had three more arms among the runtime's environment readers: `COBOL_COLLATION_WARMUP` warmed up for any
value but four lower-case words (so `OFF` warmed up), `WISEOWL_COBOL_KEYCHECK` left the key check on for any typo (`OF`), and
`WISEOWL_COBOL_SORT_MEMORY` kept 128M for a value that was not a size. `WISEOWL_COBOL_CLOCK` and `WISEOWL_COBOL_DEBUG` already stopped;
the remaining readers take any text (paths, names, locale tags) and have no unreadable value.

**The fix.** `Control/EnvironmentSetting.cs` holds the one stop, `Unreadable` (a `CobolImplementorFatalException` worded
`VAR='value' is not <vocabulary>; unset it to <default>`), and the one on/off vocabulary, `Switch` (ON, 1, TRUE, YES / OFF, 0, FALSE, NO).
Every arm now uses them, the clock pin and the debug switch included. A stop can surface only inside an activation boundary, and
`CollationRuntime.Initialize` ran in the `RunUnit` constructor, which the generated `Main` runs before `RunModule`'s boundary exists,
so it moved into `ProgramTable.RunOnThisThread` and `CallFromHost`. `FileRegistry.KeyCheck` and `SortFileTable.Memory` now read at
first use. The collation layer names no root-namespace type (DESIGN-architecture-review §8.1), so `CacheConfig.FromEnvironment`
throws a `FormatException` and `Initialize` stops the run with its message. After the fix, `COBOL_COLLATION_CACHE=abc` prints
`abnormal run-unit termination: COBOL_COLLATION_CACHE='abc' is not off, false, 0 or a positive number of keys; unset it to keep the
default (8192 keys)`, exit 1. The warm-up, key-check and sort-memory probes stop the same way, and the valid and blank values still run.

**Tests.** The tests read values, never the process environment: an unreadable value set there would stop every run unit a parallel
test class starts. `EnvironmentSettingTests` (new), `CollationKeyCacheTests.Config_Parse_*`,
`FixedFileAttributeFormatTests.AnUnreadableKeyCheckValue_StopsTheRun_NamingTheVariable` and
`SortWorkBoundTests.AMemoryValueThatIsNotASize_StopsTheRun` cover them. No golden: no COBOL program can set an environment variable.

**PB5900** came in the same group and was not worked: the owner's hold on 2014 stands (its sixth planning, PB6183).
