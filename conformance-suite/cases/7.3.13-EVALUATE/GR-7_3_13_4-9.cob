      *>--- conformance-case
      *> id: GR-7_3_13_4-9
      *> rules: [GR-7.3.13.4-9, 2014-GR-7.3.10.3-9]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:7.3.13.4 GR9 (§2014:7.3.10.3 GR9), a rule of format 2:
      *> "If no WHEN phrase evaluates to TRUE, all lines of text-2
      *> associated with the WHEN OTHER phrase, if specified, are
      *> included in the resultant text."
      *> The conditions of the first directive are false, so its text-2
      *> is compiled; the second has a true one, so its text-2 is not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVALDIR.
       >>DEFINE MYVAR AS 3
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>EVALUATE TRUE
       >>WHEN MYVAR = 1
           DISPLAY "ONE"
       >>WHEN MYVAR < 3
           DISPLAY "LESS"
       >>WHEN OTHER
           DISPLAY "FIRST OTHER"
       >>END-EVALUATE
       >>EVALUATE TRUE
       >>WHEN MYVAR > 2
           DISPLAY "MORE"
       >>WHEN OTHER
           DISPLAY "SECOND OTHER"
       >>END-EVALUATE
           DISPLAY "END"
           STOP RUN.
