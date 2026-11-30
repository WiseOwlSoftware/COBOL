# PB6244 addendum 2026-11-30: the type this note splits is now FrontendDriver in WiseOwl.Cobol.Frontend.Pipeline

kb/Work PB2246 (wave 20262216 group B) moved `src/WiseOwl.Cobol.Frontend/Pipeline/` to the namespace of its folder,
`WiseOwl.Cobol.Frontend.Pipeline`. It also renamed the type `Frontend` to `FrontendDriver` and its file `Pipeline/Frontend.cs` to
`Pipeline/FrontendDriver.cs`: CA1724 flags a type named like a namespace segment (the R2 finding on PB2246). No member changed.
Read every site of this note as `src/WiseOwl.Cobol.Frontend/Pipeline/FrontendDriver.cs`, and every member
`WiseOwl.Cobol.Frontend.Frontend.<M>` as `WiseOwl.Cobol.Frontend.Pipeline.FrontendDriver.<M>`. The line numbers are unchanged
apart from the namespace line. The pieces this note extracts take their own names, so no second rename of their callers is owed.
