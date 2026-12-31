---
heading: "### 3.14 The relaxed rules (§2023:4.2.2)"
columns: ["Id", "Rule", "Option", "Accepted", "What the program does", "Standard form"]
---
§2023:4.2.2 asks an implementation for "a warning mechanism that optionally may be invoked by the user at compile time to indicate violations of the
general formats and the explicit syntax rules of standard COBOL". It asks for the indication, not for a refusal. Source that breaks a rule of this
section is accepted, and each place draws a warning that names the rule and says what the program does. The warning is not optional. A program that breaks
any other syntax rule or general format is refused with an error.

**The class of a rule, and the option.** There are two classes, and the column "Option" tells them apart:

- *No option*: the meaning is clear. A reader of the source has one reading, the program does exactly that, and nobody is likely to have written it by
  mistake. It is accepted unless `--strict` is given.
- `--permissive`: the form can hide a mistake. It has one meaning too, but the programmer may have meant something else, so without the option it is an
  error.

What each option does with a rule of either class, with an extension (section 3.2) and with a construct the edition removed:

- none: a rule with no option is a warning, and one with `--permissive` an error. An extension is accepted, with a warning under `--flag-extensions`. A
  removed construct is an error.
- `--permissive`: a rule of either class and a removed construct are warnings. An extension is as without it.
- `--compat gnucobol`: as `--permissive`.
- `--strict`: each of them is an error.

`--strict` is refused together with `--permissive` or `--compat`.

**In the other sections of this statement** "refused" said of source that a rule of this section describes means refused where the rule is enforced: under `--strict`,
or without `--permissive` when the column asks for it.

**The standard's reading always wins.** A relaxed reading is taken only where the compiler has found that the source breaks the rule. A program of the
standard therefore means the same under every option, draws no such warning, and compiles under `--strict`.

**The code of the warning.** A rule that is checked after the text is parsed keeps the code of its error. A form that no general format has
draws **COBOL3147**; where the rule is enforced it is a syntax error. An element that is newer than the edition (`--std`) stays refused.

**`--compat gnucobol`** is `--permissive` with `ascii` as the default of `--sign-encoding`, because programs written for GnuCOBOL come with data files in
which GnuCOBOL stored the signs. That is the implementor's choice in both forms (Annex A.1 items 177 and 178), so no rule is relaxed and nothing is
reported. It is an option of its own because it changes how data is stored. An explicit
`--sign-encoding` wins. All programs of a run unit, and all programs that share a file, need the same encoding: a CALL between programs compiled with
different ones fails, and a file is not checked.

**What a program does** follows what GnuCOBOL 3.2 was observed to do. Where Wise Owl COBOL differs, the row or the text after the table says so.
<!-- maintainers: The register is `RelaxedRules` (`WiseOwl.Cobol.Editions`), and `EditionSeverityPolicy` is the one place that decides the severity from the class and
the options. `RelaxedRuleRegisterDriftTests` holds this table equal to the register and refuses a row that no compiler source names; `NonstandardUseTests` compiles a
sample of each row under each option. -->
