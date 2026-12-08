## Entry 4510 — 2026-12-08 02:33 PST — PB6912 steps 1 and 2: the host entry's node-set additions and its attributes as nodes

kb/Work PB6912 (PB6838 P2's last step) converts the host entry class. This branch takes its first two steps and SPLITs
before the producers (step 3), whose needs the addendum `kb/Work/PB6912/2026-12-08-node-set-landed.md` records.

**Step 1, the node set.** `ParameterDecl.RefKind` (ref only) with `SignatureType`, `ParameterDecl.Attributes`,
`MethodDecl.ReturnAttributes`, and attribute arguments as expressions (a constant or an `ArrayInit` of constants). D12 refuses
an out/in parameter, a by-ref default (CS1741), a by-ref parameter array (CS1611) and a lambda's by-ref parameter. D15 refuses a
non-constant or ill-typed array element, a non-attribute element type and an attribute on a lambda's parameter. D7, D16, D19 and
B1 compare the signature type. The C# printer now writes a block-bodied lambda and a closure environment (captured locals
declared with no initializer). That made definite assignment of a captured variable reachable, so `EmitBodyChecker` now
enforces it (CS0165). Planted defects D12i-l, D15d-k and B1k. `HostEntryNodeSetTests` compiles the host entry's shapes with
Roslyn. Two tests that pinned the old refusal (a printer that threw on a block lambda) now pin the C# error instead (CS0159) or
use a still-unbuilt node.

**Step 2.** `RepositoryAttributeNodes` lowers an `AttributeApplication` to an `AttributeUse`. `RepositoryAttributeNodesTests`
holds it to the text renderer's spelling, token for token, over every encoding fixture. A first attempt routed the text
renderer through holes. It broke 25 repository tests: a hole needs a lowering scope, and the renderer runs outside one too.
So the text path was restored.

**Ride-alongs.** One connector per object is §2023:9.3.1 (FileRegistry, CobolFile, FileModel, and CobolObject, which the sweep
found). Its implicit CLOSE at deletion stays §2023:9.1.4. Both citations were checked with cite.py. The /skill-doctor line in
tooling_check.py names the Stats tab of /plugin.

**Proof.** Conversion oracle against 7ed0c98fa4: 9534 of 24438 cases moved their tree and/or C# text, and the Roslyn IL and
diagnostics are identical. The targeted unit tests passed 513/513 (Lowering.Tree, Repository, HostEntryShapeDrift).

**Stop rule.** `git diff -w` of src: 235 added and 46 deleted, 281 lines. Add this to C.

