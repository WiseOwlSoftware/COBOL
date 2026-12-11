## PB6176: a diagnostic about a data item prints its own name and its REDEFINES target as written

Re-probe (build 0/0, `--std 2002`, U+10A0 words): `01 R<U+10A0>2 REDEFINES NOSUCH<U+10A0>X`, `SAME AS`, VALUE, OCCURS and table-element diagnostics printed the item's own name as the private-use stand-in ('R2', 'S3'), and COBOL1654 printed the REDEFINES target as 'NOSUCHX'.

Fix, at the one place a name is read for a message: `DataItem.DisplayName` (`WrittenName ?? CobolName ?? "FILLER"`), `DisplayNameOrClrName` and `FileModel.DisplayName` replace `CobolName` in about 500 binder message interpolations; `DataBinder.BindEntry` names the entry by its written spelling (`entryName`) for the messages raised while it binds; a REDEFINES target carries `RedefinesTargetWritten` (the target's token) and messages read `RedefinesTargetDisplayName`. Arm swept: the `x.CobolName`, `x.CobolName ?? "FILLER"` and `x.CobolName ?? x.ClrName` shapes (a paragraph's name in ProcedureRangeRules and the compiler-temporary names stay, listed in the drift test). A FILLER named by a bare `{x.CobolName}` now prints FILLER instead of nothing.

Tests: `UndefinedNameWrittenTextTests.DiagnosticsAboutAnItem_PrintItsOwnNameAndRedefinesTargetAsWritten` (2002, 2014, 2023), `DiagnosticItemNameDriftTests` (a message that interpolates `CobolName` or `RedefinesTargetName` is refused), conformance case `pb6176-redefines-and-own-name-printed-as-written`. The CIL admission pins, the repository record reasons and the backend contract list name the new members.

Still open on PB6176: a PROGRAM-ID name in the listing and a DEBUG or capacity register entry.
