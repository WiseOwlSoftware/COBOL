**Report-back to account 1 (wave 20262404 group A): the wiring package's premise fails at section 4.5 item 1, so it was not
wired.** Measured at d6ce378ef8 (main 6c995db8be plus the printer-size decision).

**What the package assumed.** The checkpoint-and-wiring decision wires `CilBackend` to `IlPrinter`, promotes the pilot rows
that meet section 4.5, and deletes the interim lowering, so that explicit `--backend cecil` and `srm` keep compiling what they
compile today. A program is admitted under the explicit policy only when every node's family is at least Converted, and every
module has ProgramShell nodes, so nothing is admitted unless ProgramShell is Converted.

**Item 1 (structure) fails for four of the seven pilot families.** Converted means "its members build only nodes"
(`EmitFamilyStatus.Converted`), and the build enforces it per FILE: WOCA0006 refuses any `CodeWriter` call in a file of a
Converted family (`ConvertedFamilySources.txt`), and `UnconvertedCSharpRatchetDriftTests.NoMemberOfAConvertedOrLoweredFamilyWritesRawText`
refuses a listed member. The members of each pilot family on `UnconvertedCSharpSites.json`:

| Family | Raw members | Which |
|---|---|---|
| ProgramShell | 7 | `DispatchEmitter.EmitDispatchMethod`, `EmitDispatcher`, `EmitUseMachinery`; `ProgramClassEmitter.EmitProgramClass`; `ProgramEmitter.Emit`; `ModuleRegistrarEmitter.EmitEntryWrapper`; `ObjectComputerEmit.EmitMembers` |
| Move | 9 | `MoveEmitter.EmitStore` (the elementary store itself, :169, :229, :234), `EmitReceiver`, `EmitElementMoves`, `EmitGroupMove`, `EmitGroupToElementaryMove`, `EmitInPlaceStore`, `EmitOverlapStore`, `VariableLengthGroupMove`; `CorrespondingEmitter.Deferred` |
| Display | 3 | `AcceptDisplayEmitter.EmitDisplay` (:61), and `EmitAcceptDevice`, `EmitAcceptTemporal` (ACCEPT members in a file the Display row owns) |
| Set | 15 | `SetEmitter.EmitSetTo`, `EmitSetUpDown`, `EmitSet`, and twelve more |
| ZonedIntegerData, AlphanumericData, Termination | 0 | |

**Why ProgramShell cannot be Converted while any statement family is Unconverted.** `DispatchEmitter.EmitDispatchMethod` opens
the text run (`w.OpenStatements()`) through which every statement of an Unconverted family writes its C#: the census's raw sites
show it (`raw_sites`: `DispatchEmitter.cs#EmitDispatchMethod` on 496 of the sampled trees whose other families are all pilot
families). So the hatch's door lives in a file of the shell, and a file-level WOCA0006 makes the shell's conversion wait for
every statement family. The shell's own residue (GLOBAL bridges, omitted-argument presence, the EC dispatch, segments, the USE
machinery, the OBJECT-COMPUTER classification, the registrar's entry wrapper) is the shapes of other families written in shell
files.

**The census numbers** (`cil_census.py run --no-build --sample 5 --no-run`, cache off, 4,891 of the population's cases;
`E:/COBOL-coord/scratch/acct1-p3c/w20262404a/census-cold-s5.jsonl`):
- csharp compiles 2,244; the interim lowering (cecil and srm alike) writes an image for 90. (The census's 409 cecil "Success"
  includes 319 nist-continuity compiles that write no image under any writer and lower no tree.)
- Wired with the honest table (ZonedIntegerData, AlphanumericData, Termination Converted; item 1's three): 0 admitted, so all
  90 move to CIL0001 and none still compiles.
- Wired with all seven pilot rows Converted (what item 1 forbids today): 143 admitted, all 90 of today's among them, 53 new; 142
  without Set.

**What is needed first (a package each, before the wiring):** (1) move the hatch's door out of the shell's files into the hatch
mechanism (a member no family owns), so the shell's conversion stops waiting on the statement families; (2) convert or re-home
the shell's residue by shape to the families that own it (FamilySource members already partition a shared file; WOCA0006 needs
the same member rule, or the members move to files of their own); (3) convert Display's `EmitDisplay` arm and move the ACCEPT
members to the Accept row; (4) convert MOVE's remaining arms. Until then the wiring would refuse every program under explicit
cecil and srm, which the checkpoint decision rules out. PB6918 and PB6867 stay open on the same wiring.
