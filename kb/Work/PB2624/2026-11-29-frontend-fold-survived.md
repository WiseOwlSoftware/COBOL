## Correction (2026-11-29, kb/Work PB6334)

The landing record `2026-11-22-landed.md` says of the relational-operator fold: "ONE fold remains,
`ConditionBinder.MapOperator`; the frontend copy is gone". That was false at the time: `git grep -n "MapOperator(string"
-- src` on ebfb09be34 (and on the R2 pin 9e65164eb) named `CompileTimeExpressionEvaluator.MapOperator` beside the
binder's. PB6334 deleted both and replaced them with the one token-typed fold, `RelationalOperators.Of`
(src/WiseOwl.Cobol.Frontend/Parsing/RelationalOperator.cs), which `RelationalOperatorFoldTests` pins.
