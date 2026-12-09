# PB6243 addendum 2026-11-30: Frontend.cs is FrontendDriver.cs

kb/Work PB2246 (wave 20262216 group B) renamed the type `Frontend` to `FrontendDriver`, moved it into the namespace
`WiseOwl.Cobol.Frontend.Pipeline`, and renamed its file to `src/WiseOwl.Cobol.Frontend/Pipeline/FrontendDriver.cs`. No member
changed. This note's sites `Frontend.LexAndParseOnce` and `Frontend.ReportDebuggingLinesBreakingTheProgram*` are now members of
`FrontendDriver` in that file.
