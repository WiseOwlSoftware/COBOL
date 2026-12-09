## Entry 4532 — 2026-12-08 13:17 PST — Published record members named like the host entry class keep their names

PB6919. A published record member whose sanitized name equals the host entry class's name was renamed `<NAME>_2`, because the C# printer spelled a nested record's
type fully qualified (`Host.Record`) and a member named `Host` captures that first name in an expression. The re-probe: `PROGRAM-ID. CobolNum.` spells the runtime's
`CobolNum` type, so its class is `CobolNum_2`; a record item `CobolNum-2` is that name as a member. Dropping the reservation alone gave CS0120 on
`CobolNum_2.LK_G_Record.__TryGet(...)`.

The fix is at the printer: `CSharpExprPrinter.StaticQualifier` roots the type of a static call, field or method group, when it is nested in another module type, at the
module namespace (`global::Cobol.<S>.Host.Record`); a type in a type context finds only types and stays as written. `PublishedRecordEmitter.Emit` no longer reserves the host
class. Golden: `HostEntryTests.AHost_KeepsAMemberNamedLikeTheEntryClass_UnrenamedInThePublishedRecord` (a 2023 host run; the member keeps `CobolNum_2` at a record and in a nested group).
No conformance-suite case: this is a generated name of the host API, no ISO rule. Sibling sweep: the three static-access arms of the expression printer (field, call, method group)
all go through the one helper; `Reserve(` has no other host-class reservation.

