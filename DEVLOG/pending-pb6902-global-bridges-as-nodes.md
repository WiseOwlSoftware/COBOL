## PB6902: a contained program's GLOBAL bridges as emit-tree nodes, a by-reference property (rule B12), and a nested type printed as its own type

Wave 20262433 group A (PB6902, PB6906), built on train-20261209T225422Z (PB6969 and the w20262430a conversions, DEVLOG 4594), merged first.

**Re-probe.** Both notes were `half`. On 8f203549b4 the hatch ratchet still listed `ProgramClassEmitter.EmitProgramClass`, the dispatcher's doors and
`ProgramEmitter.Emit`, and their producers (`OoEmitter`'s backings, `SequentialIoEmitter`, `TransactionEmitter`, the statement emitters) had not
converted since the last re-probe (w20262428a). The one text the shell still wrote for itself was the GLOBAL bridges, the `ref` alias and the cell alias
a contained program declares for each member of a containing program's GLOBAL data (§2023:13.18.27.4 GR2: "may reference that name without describing it
again"). The re-probe had parked them because "the target member's kind is declared by text".

**Fix shape.** The kind is a fact of the container's binding: `OoEmitter.DeclaresAsProperty` names the members the two backing renderers declare as
properties (an EXTERNAL record's cell and backing, an ADDRESS-OF-taken record's backing, a BASED root's cell and backing), read off the lists those
renderers iterate, and every other bridged member is a field. `ProgramClassEmitter.GlobalBridge` then states each bridge as a `PropertyDecl`:
`private ref T X { get { return ref anchor.X; } }`, or `private StorageCell X { get { return anchor.X; } }` for a cell, with the anchor
(`ProgramClassEmitter.Anchored`, the `__outer` chain or the container's class for a RECURSIVE program's static data) as nodes. The node set gained a
by-reference return on a get-only property: D10 checks the variable's type, and rule B12 holds the getter to a place that outlives the call (CS8168,
CS8170, CS8150 on its three planted defects, each compiled by Roslyn). `PlaceRenderer.Anchored`, the text form, had no other caller and is deleted.

**What the first capture found.** 110 oracle cases failed their tree check with `B1: … declares no field 'R'` in Move, Display and Set nodes: a contained
program whose bridges were its only text now had no class-body door, so B1 checked the references `PlaceTree` made, and `PlaceTree` named a bridged root
as a field of the class. `PlaceTree` now reads a bridged root or index cell (`ProgramClassEmitter.ReferenceBridges`) as the `DerefPlace` of the bridge's
getter. It prints the same name.

**What the probe found.** `recf.cob` (a RECURSIVE program with GLOBAL working storage, a contained program and a doubly contained one) hung: the C#
printer printed a nested type's members with the TOP type as the type being printed, so the container's static `S` printed bare inside the bridge
`ref long S => ref S;` and bound to the bridge itself. `CSharpExprPrinter.Nested` prints a nested type's members with it as their type; the probe prints
`0042 07 HELLO GRP SBAS` / `DEEP 0042 08 HELLO`, as main's build does. A static profile of a container read in a contained program now prints qualified
(`_PRG_NMOUTER._P_…`, `NumericMoveTests`).

**Proof.** `compare_oracle.py --conversion --families ProgramShell --base 8f203549b4`: `=== ARCH-ORACLE: CONVERSION — 378 of 24471 cases moved their tree
and/or C# text and nothing else: the Roslyn IL and the diagnostics are identical ===`. The 14 emitted-C# snapshots pass with no re-record.

**Tests.** `EmitDeclarationRulesTests` (B12, B12b, B12c planted and compiled; the sound by-reference module, which also pins the nested type's
qualified static), `PlaceTreeTests.ABridgedMember_IsTheVariableItsGetterReturns_AndAnOwnMemberIsAField`; Unit filter over `Lowering.Tree` and the
linkage and GLOBAL drift classes: `Passed! - Failed: 0, Passed: 482`; Characterization `Passed! - Failed: 0, Passed: 39`.

**Rows.** None: a behaviour-neutral conversion. Both notes stay `half`; what remains is other families' producers (the addenda list them). PB6906's
stale `blocked_by: [PB6954]` is cleared.
