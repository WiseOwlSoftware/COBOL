## Entry 4527 — 2026-12-08 11:13 PST — PB6804: a diamond's second arm may override BASE's New and a common superclass's method

Wave 20262381 group D (PB5580, PB6712, PB6804; kb/Work PB6804 landed, PB5580 and PB6712 stay `half`).

**Re-probe.** `E:/COBOL-coord/scratch/review-w2342a/src/p2c.cob` at b139d441aa still failed in Roslyn: CS0508 on R2C's
`__New` and `__FactoryObject` (the carried class's override returned its class interface over BASE's `CobolObject?`) and CS0738
on both halves of R2D's copy (the copy's slot is R2B's covariant override, which cannot implement the interface member typed
`__CLASSIF_R2C?`). The sibling sweep found two more arms of the same mechanism: an override in a carried class of a USER method
of a common superclass returning ACTIVE-CLASS (CS0508 against the superclass's class type, CS0738 on the copy; `p2g.cob`), and
every INVOKE of New or FactoryObject through a reference to a carried class, override or not (CS1061: the class interfaces left
BASE's methods out; `p2f.cob`).

**Fix, one rule in two places of `OoEmitter`.** (1) `OoReturnClrType`, now over `OoReturnProjection`, keeps the overridden
method's C# return type for every override whose result crosses as a C# interface (an interface-name or a carried class) over a
method whose C# return type is a class; it held only for the universal class, and a BASE method's projected type is now the
runtime's `CobolObject?` (`EmitSuperEntry`'s own BASE arm is deleted). (2) `EmitClassInterfaces` declares BASE's methods too and
types each member by the return type of the root of its override chain (`OverriddenRoot`). C# implements an interface member
through an override's overridden member, which a scratch C# program showed before the change: `FB2? New()` overriding
`O? FB.New()` implements `O? IFC.New()`. So the copy implements the member through the other arm's override. The INVOKE sites
already narrow an object-reference result to the receiving item, so nothing else changed. `docs/OO_DESIGN.md` states both rules.

**Goldens.** `pb6804_second_arm_overrides_new` (accepted at 2002, the introducing edition; expected lines derived from
§2002:9.3.5 GRL2.2, §2002:8.4.2.8.3 GR3 and §2002:11.6.3 GR2: C-NEW, C-ME, C-FO through P68C, then B-NEW and B-ME for the P68D
object reached through a P68C reference, and P68D's FactoryObject is BASE's); the 85 refusal
`pb6804-second-arm-overrides-new-at-85` (COBOL0900). The program also runs at 2023 with the same output.

**PB6712 re-probed.** Nine COBOL-85 programs aimed at reachable run-time messages print no §2023 citation, and the ratchet's 280
lines classify as 87 checking-gated raises, 33 internal invariants and 160 others (addendum
`kb/Work/PB6712/2026-12-08-reprobe-85-runtime-messages.md`); the note stays `half`. **PB5580** stays `half`: its open part is
COBOL8989, debt recorded by `PB5580/2026-12-05-decision-copy-of-no-source-class.md`, which this wave did not reopen.

**Rows.** None closed: PB6804 is one emitted shape under PB5580's 2002-GR-11.2.3-2 (PARTIAL for COBOL8989).

**Tests.** Conformance `DisplayName~pb6804|pb5580|ExternalRepositoryClassImport|StandardClassBase|OoSpine`: Passed 144, Failed 0
(both new tests Passed in its Conformance.trx); Conformance `FullyQualifiedName~Oo|pb5580|...`: Passed 438; Unit
`MethodAbiPair|InheritanceClosure|Oo|MethodRoster`: Passed 3568; `ReturnCovariance` Unit 5 and the pb1499 goldens 4 passed.

**The train gate's two reds, fixed at their root (wave 20262387 group A).** Train 20261208T143603Z went RED on this branch with two
Unit failures, both reproduced on the cherry-picked tree at 4949ed55e0. (1) `NameTableOwnershipDriftTests` named a STALE entry of
`tests/WiseOwl.Cobol.Tests.Unit/Listing/name-comparisons.json`: the `OoReturnClrType` comparison with `UniversalClrName` that the
fix above deleted; the entry is deleted (the file only shrinks). (2) `RepositoryRoundTripCorpusTests` failed on the new golden:
P68C's FACTORYOBJECT returning item bound as `__FACTORYIF_P68C?` (P68C is carried, so its reference is its factory interface)
and decoded from its record as `__FACTORY_P68C?`. Whether a class is carried is a fact of the class table, like its CLR name,
so the record's description cannot state it and the decoder dropped it. `RepositoryCodec.Names` now hands it to the decoder
with the name (`IdentityName.Carried`), which is what both production decoders pass (`MetadataRepositoryProvider.Decode`,
`RepositoryCheck`); an imported class's `IsCarried` is set when its symbol is made, not in `Complete`, so a record decoded first
that names it already sees the fact; and the corpus round trip decodes in the publishing group's own scope
(`RepositoryCodecTests.DecodeInOwnScope`, the names `RepositoryCheck` uses). The sibling sweep of every `ObjectRefDescriptor`
construction that resolves a class found one more site without the fact, the SELF/SUPER view in `OoBinder`, now given it.
Unit `Repository|NameTable|Oo|MethodAbiPair|InheritanceClosure|MethodRoster|ReturnCovariance|HostEntry|ExternalRepository`: Passed
3769, Failed 0; Conformance `pb6804|pb5580|ExternalRepository|StandardClassBase|OoSpine|Oo|oo_|pb1499`: Passed 547, Failed 0.

