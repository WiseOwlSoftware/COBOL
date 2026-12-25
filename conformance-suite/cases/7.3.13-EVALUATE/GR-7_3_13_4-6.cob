      *>--- conformance-case
      *> id: GR-7_3_13_4-6
      *> rules: [GR-7.3.13.4-6, 2014-FMT-7.3.10.1, 2014-GR-7.3.10.3-6]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:7.3.13.4 GR6 (§2014:7.3.10.3 GR6), a rule of format 1:
      *> "If the END-EVALUATE phrase is reached without any WHEN phrase
      *> evaluating to TRUE, or without encountering a WHEN OTHER
      *> phrase, all lines of text-1 associated with all WHEN phrases
      *> are omitted from the resultant text."
      *> VAL is 1, no WHEN has that value and there is no WHEN OTHER:
      *> only the two DISPLAY statements around the directive are
      *> compiled.
       >>DEFINE VAL AS 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVDIR.
       PROCEDURE DIVISION.
           DISPLAY "START"
       >>EVALUATE VAL
       >>WHEN 2
           DISPLAY "TWO"
       >>WHEN 3
           DISPLAY "THREE"
       >>END-EVALUATE
           DISPLAY "END"
           STOP RUN.
