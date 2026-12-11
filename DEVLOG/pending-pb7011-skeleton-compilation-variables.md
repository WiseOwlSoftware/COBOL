## PB7011: an imported skeleton is expanded under the compilation variables of its definition

A parameterized class whose constant entry reads `01 K CONSTANT FROM XV.` under a `>>DEFINE XV` compiled in its library and was refused
(COBOL1547, COBOL2364) in a client that expanded it from the repository: `BindSession.NewDataBinder` seeded every element, an
expansion's included, with the importing group's own compilation-variable table. §2023:7.3.11.4 GR1 scopes a definition to the text that
follows its DEFINE, and that text is the defining group's.

Re-probe on main 5c76f17892: `ExpansionCompilationVariablesTests` red 3 of 4 (a DEFINE before the class with the client defining
nothing, a DEFINE inside the class with the client defining nothing and defining 9). The fourth (DEFINE before, client defines 9)
passed by reading the CLIENT's 9; the test now runs the client and asserts the library's 5.

Two mechanisms. (1) Recording: a skeleton was published under the variables at its first line, so a DEFINE written inside it was lost;
`CompileInputs.AtDefinition` takes them as of the definition's end (source reading one early was refused when the library compiled). (2)
Reading: `ExpansionOrigin.Variables` re-reads the recorded `>>DEFINE` lines with the one directive driver
(`CompilationVariableTimeline.FromDirectiveLines`) for a skeleton read from the repository, and `NewDataBinder` seeds the expansion's
class, object, factory and interface binders with it. A skeleton written in the group keeps reading the group's table at the entry.

Goldens `pb7011_skeleton_reads_its_definitions_define` (accepted from 2002, the client defines XV as 9 and K stays 5) and
`pb7011_skeleton_define_refused_at_85`. Sibling sweep: the other arms of the seeding (program units) never carry an expansion; the
skeleton's AS-phrase name (`PreBindConstants.Identify`) still reads the group's table, a rare shape noted in the report.
