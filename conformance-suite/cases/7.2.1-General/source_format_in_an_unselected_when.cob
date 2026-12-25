      *>--- conformance-case
      *> id: source_format_in_an_unselected_when
      *> rules: [GR-7.2.1-p7, 2002-GR-7.1-1, 2014-GR-7.2-p6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.2.1 (§2014:7.2, §2002:7.1), step 1, on the "false path
      *> of an IF or EVALUATE directive": "SOURCE FORMAT directives in
      *> the false path shall be processed to correctly interpret input
      *> lines."
      *> The WHEN phrase is not selected, so its DISPLAY statement is
      *> omitted; its SOURCE FORMAT directive is processed all the same,
      *> so the last lines, which begin in the first position, are free
      *> form. Read as fixed form, they start in the sequence number
      *> area and are no statements.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCFWHEN.
       PROCEDURE DIVISION.
       MAIN-P.
       >>EVALUATE 1
       >>WHEN 2
       >>SOURCE FORMAT IS FREE
DISPLAY "NOT SELECTED".
>>END-EVALUATE
DISPLAY "FREE AFTER WHEN".
STOP RUN.
