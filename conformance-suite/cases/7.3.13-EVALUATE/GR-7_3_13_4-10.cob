      *>--- conformance-case
      *> id: GR-7_3_13_4-10
      *> rules: [GR-7.3.13.4-10, 2014-FMT-7.3.10.1, 2014-GR-7.3.10.3-10,
      *>    FMT-7.3.13.2, GR-7.3.13.4-9, 2014-GR-7.3.10.3-9]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:7.3.13.4 GR10 (§2014:7.3.10.3 GR10), a rule of format 2:
      *> "If the END-EVALUATE phrase is reached without any WHEN phrase
      *> evaluating to TRUE, or without encountering a WHEN OTHER
      *> phrase, all lines of text-1 associated with all WHEN phrases
      *> are omitted from the resultant text."
      *> The condition of each WHEN is false and there is no WHEN OTHER:
      *> only the two DISPLAY statements around the directive are
      *> compiled.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVALDIR.
       >>DEFINE MYVAR AS 1
       PROCEDURE DIVISION.
           DISPLAY "START"
       >>EVALUATE TRUE
       >>WHEN MYVAR = 2
           DISPLAY "TWO"
       >>WHEN MYVAR = 3
           DISPLAY "THREE"
       >>END-EVALUATE
           DISPLAY "END"
           STOP RUN.
