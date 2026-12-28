## 2026-12-12 - first seven 85-only witnesses of the slice (wave 20262481, group A)

Seven accepted, portable, 85-only tests, each run on Wise Owl and on cobc 3.2.0 (`-std=cobol85`), both PASS, each GnuCOBOL verdict recorded and
the points record re-recorded: `III@1985-section-preamble/pb7028_integer_forms_85` (rows `1985-GR-III.2-p141`, `-L2.2`, `-SR-III.2-p142`),
`pb7028_variable_in_arithmetic_85` (`-p323`), `pb7028_pseudo_text_delimiter_85` (`-SR-III.2-p230`), `pb7028_section_header_forms_85` (`-SR-III.2-p275`),
`IV.7@1985-REFERENCE-FORMAT/pb7028_area_a_and_area_b_85` (`1985-SR-IV.7.2-p4`, `-p5`, `1985-SR-IV.7.3.3-p2`, `1985-SR-IV.7.4-p7`),
`IV.4.4@1985-EXPLICIT-AND-IMPLICIT-SPECIFICATIONS/pb7028_next_executable_statement_85` (`1985-GR-IV.4.4.2-1`, `-p5`, `-p7`, `-L2.3`, `-L2.4`) and
`IV.6.4.3@1985-Scope-of-Statements/pb7028_nested_scope_terminators_85` (`1985-GR-IV.6.4.3-p4`). `suite_status.py --edition 85`: rows 682 -> 666, NIST 3935 -> 3927.
The slice's other rows are not started; no read-only refuter ran (the implementer has no agent to spawn), so the seven tests' expected output is derived and
checked by two compilers only.
