## Entry 4690 — 2026-12-11 20:25 PST — PB7011: an imported skeleton is expanded under the compilation variables of its definition

A parameterized class whose constant entry reads `01 K CONSTANT FROM XV.` under a `>>DEFINE XV` compiled in its library and was refused
(COBOL1547, COBOL2364) in a client that expanded it from the repository: `BindSession.NewDataBinder` seeded every element, an
expansion's included, with the importing group's own compilation-variable table. §2023:7.3.11.4 GR1 scopes a definition to the text that
follows its DEFINE, and that text is the defining group's.

Re-probe on main 5c76f17892: `ExpansionCompilationVariablesTests` red 3 of 4 (a DEFINE before the class with the client defining
nothing, a DEFINE inside the class with the client defining nothing and defining 9). The fourth (DEFINE before, client defines 9)
passed by reading the CLIENT's 9; the test now runs the client and asserts the library's 5.

Two mechanisms. (1) Recording: a skeleton was published under the variables at its first line, so a DEFINE written inside it was lost.
A variable's value is positional (GR1; GR2's OFF, GR3's OVERRIDE and a POP change it), and the recorded text holds no directive line, so
`CompileInputs.AtDefinition` records the table at the first token and then each change inside the definition at the ordinal of the token
it precedes (`RecordedVariables`, lines `@k >>DEFINE ...`). The branch's first cut recorded ONE table, the one at the definition's end,
which its review (R1-1) refuted: `01 KA CONSTANT FROM XV.` before a `>>DEFINE XV AS 7 OVERRIDE` inside the class read 7 in the client
where the library read 5, and an inside `>>DEFINE XV OFF` refused the client (COBOL1547, COBOL2364). Each recorded line states the name's value as a literal: the round-2 review (R2-1) refuted recording the
operand as written, since `>>DEFINE YV AS XV + 1` replayed after a later OFF of XV failed the client with an internal compiler error,
and after a later `>>DEFINE XV AS 5 OVERRIDE` read 6 where §2023:7.3.11.4 GR6 gives the 2 of the expression at its DEFINE. (2) Reading: an expansion's tokens
carry their ordinal (`ExpansionToken.Ordinal`); `ExpansionOrigin.Variables` reads the record with the one directive driver
(`CompilationVariableTimeline.FromDirectiveLines`) into a `CompilationVariableScope` that `NewDataBinder` seeds the expansion's class,
object, factory and interface binders with, and a constant entry's FROM reads it at the entry's first token. The expansion's own
compilation (`ExpansionAssemblies`) is given the changes back as directive lines at their places in its text. A skeleton written in the
group keeps reading the group's table at the entry's line.

Goldens `pb7011_skeleton_reads_its_definitions_define` (accepted from 2002, the client defines XV as 9 and K stays 5) and
`pb7011_skeleton_define_refused_at_85`; `ExpansionCompilationVariablesTests` runs an OVERRIDE, an OFF and a PUSH/POP inside the definition, and names defined AS an expression before and inside it,
imported and in the group (red before the positional record: `KA 7 KB 7` for `KA 5 KB 7`). Sibling sweep: the other arms of the seeding (program units) never carry an expansion; the
skeleton's AS-phrase name (`PreBindConstants.Identify`) still reads the group's table, a rare shape noted in the report.

