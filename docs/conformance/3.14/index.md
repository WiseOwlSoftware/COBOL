---
heading: "### 3.14 The relaxed rules of the compatibility mode (§2023:4.2.2)"
columns: ["Id", "Rule", "Accepted with `--compat gnucobol`", "What the program does", "Standard form"]
---
Without `--compat` every rule of this section is enforced: a program that breaks one is refused. `--compat gnucobol` accepts the
programs that GnuCOBOL accepts in its default mode where they break a rule below, and only there. §2023:4.2.2 asks an implementation
for "a warning mechanism that optionally may be invoked by the user at compile time to indicate violations of the general formats and the
explicit syntax rules of standard COBOL". Here the warning is not optional: each place that breaks a rule draws one, and it says what the
program does.

**The standard's reading always wins.** A relaxed reading is taken only where the compiler has found that the source breaks the rule, so a
program that keeps every rule means the same with the mode and without it, and draws no such warning.

**The code of the warning.** A rule that is checked after the text is parsed keeps the code of its error. A form that no general format has
draws **COBOL3147**; without the mode it is a syntax error. An element that is newer than the edition (`--std`) stays refused.

**The mode includes `--permissive`,** because GnuCOBOL has the elements that later editions removed. `--permissive` alone relaxes none of these
rules; it accepts a word that only a later edition reserves, as a program-name too.

**The mode makes `ascii` the default of `--sign-encoding`,** because programs written for GnuCOBOL come with data files in which GnuCOBOL stored
the signs. That is the implementor's choice in both forms (Annex A.1 items 177 and 178), so no rule is relaxed and nothing is reported. An explicit
`--sign-encoding` wins. All programs of a run unit, and all programs that share a file, need the same encoding: a CALL between programs compiled with
different ones fails, and a file is not checked.

**What a program does** follows what GnuCOBOL 3.2 was observed to do. Where Wise Owl COBOL differs, the row or the text after the table says so.
<!-- maintainers: The register is `RelaxedRules` (`WiseOwl.Cobol.Editions`); `RelaxedRuleRegisterDriftTests` holds this table equal to it and refuses a row that no
compiler source names. -->
