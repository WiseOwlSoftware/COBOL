## Entry 4204 — 2026-11-30 19:36 PST — PB6433, PB6525: the keyed host handle is one StoreHandle, and what a CLOSE under commit control kept is asked through one seam

Wave 20262233 group A finished the commit-control kept-state pair its predecessor (w20262228a) left unstarted. Both notes are
R2 findings of the PB1754 review (`process_only`, behavior-neutral restructurings, no inventory row).

**PB6433 (KeyedConnector's host handle).** The keyed connector held its one host handle as four parallel fields (`_store`, `_handle`,
`_regions`, `_coherent`) and the handle a CLOSE under commit control kept as a fifth shape (`KeptHandle`), and every arm of the
kept-state lifecycle (TakeFileLock's adoption, RetakeKeptHandle, AbandonOpen, CloseCore, the dead-owner settle) moved the four
together by hand: `(_store, _handle, _regions, _coherent) = (null, null, null, false)` five times. They are now one record,
`StoreHandle` (stream, `SafeFileHandle`, region endpoint, access, share), taken by `StoreHandle.Take` and given up by
`StoreHandle.Close` (the endpoint before the handle, kb/Work PB3549's order, written once where `ReleaseFileLock` and
`KeptFile.GiveBack` each wrote it), with the coherence rule (`StoreHandle.Coherent`, 2.2.1.7) beside the share mode it is derived
from. The open connector holds one `_storeHandle`, and the CLOSE keeps that same object (`KeptFile.Handle`), so an adoption is
`_storeHandle = kept` and a keep is a move. The members the stored 1985 code reads name (`OpenCore`, `CloseCore`, `Attach`,
`AttachHandleTo`, `JournalCreation`) keep their names and files.

**PB6525 (the kept-handle protocol written twice).** The sequential and keyed connectors each overrode four FileConnector hooks
about their kept handle (`HoldsKeptHandle`, `KeptHandleExcludesEveryOpen`, `HeldByAnotherHandle`, `GiveBackForRemoval`) and each
wrote the probe's give-back-and-retake rule and the DELETE FILE's give-back in full. Now each organization states one fact
(`KeptHandleShare`) and builds one object (`KeptGiveBack()`, a `KeptHandleGiveBack`, which is `RemovalGiveBack` renamed and given
the give-back itself), and `FileConnector` answers all four once. The state a ROLLBACK leaves on a removed file
(`_fileRemoved` in both) is `FileConnector.FileRemovedByRollback`, noted with the Table 19 suspension by
`NoteFileRemovedByRollback` (was `SuspendRunUnitFileLock`). The re-creation after the ROLLBACK stays per organization, with the
reason in DESIGN-architecture-review §8.3's new row: a keyed store creation under its own entry mutex and a sequential writer
reopened under the lock test's are different mechanisms, and their host-refusal mappings differ (a lead below).

**Re-probe.** Both notes are structural; the R2 sites were re-read on main 3df08c4f8a and matched (KeyedConnector 1370 lines,
the four fields, both `HeldByAnotherHandle` overrides, both `_fileRemoved` fields). No COBOL probe applies.

**Pinned by** `KeptHandleSeamDriftTests` (the two questions non-virtual in the base, the two hooks in each organization, no
organization `_fileRemoved`, one `StoreHandle` field and no stream, safe handle or endpoint field beside it).

**PB6520** (the FileSupport.cs split) was not attempted: its landing needs the 1985 re-read of 33 stored code reads
(kb/Work/PB6520's addendum), which is the code-read lane's reader and refuter.

**Leads found in review** (not fixed: each changes behavior): the sequential kept handle is never retired for an ABSENT file
(`SequentialConnector.RetireWhatWasKeptOfAnotherFile` asks Present only, the keyed one both), and a refused keyed re-creation
answers '30' where the sequential one maps the host's refusal through `FileStatusCode.ForWriteFailure`.

