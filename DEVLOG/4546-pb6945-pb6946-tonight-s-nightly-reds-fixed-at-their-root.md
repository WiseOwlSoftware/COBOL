## Entry 4546 — 2026-12-08 20:42 PST — PB6945, PB6946: tonight's nightly reds fixed at their root

The 2026-12-08 nightly failed three jobs. **D3 member census (PB6945):** BASE's non-virtual SUPER target
`__SUPER_4_BASE___New` lacked `[GeneratedCodeCallable]`; its twin `__SUPER_4_BASE___FactoryObject` had it. PB6804's new
2002 test is the first program to call it, so the census found a generated reference the CIL backend's catalogue does
not hold. The attribute is now on the member, and those two are every SUPER target the runtime declares. **Shard spread
(PB6946):** the spread is within its limit (1.47x), but 13 unweighted classes (ConstantFoldDifferentialTests from PB6898
the heaviest) were 0.11 of a mean shard; `shard_weights.py generate` regenerated the weights. **Toolchain BEHIND**
(dotnet-sdk 11.0.101, pwsh 7.7.1) is the owner's held bump (PB5459) and is not changed here.

