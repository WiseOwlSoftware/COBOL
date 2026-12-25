*>--- conformance-case
*> id: pb506-report-value-not-repeating
*> rules: [SR-13.18.63.3-35, 2014-GR-13.15.3-3,
*>    2014-SR-13.18.63.2-29, 2002-SR-13.16.61.2-26, 2002-GR-13.13.3-3,
*>    GR-13.15.4-3]
*> flag: {kind: syntax, at: {from: 2002}, why: "The number of operands against the repetitions is visible in the source"}
*> control: pb506-report-value-not-repeating-ok
*> requires: [A.4.11]
*> source-format: free
*>---
      *> §2023:13.18.63.3 SR35: "If the VALUE clause has more than one
      *> operand, the entry shall be a repeating entry or shall be
      *> subordinate to a repeating entry. The number of operands of the
      *> VALUE clause shall be equal to the number of repetitions of the
      *> repeating entry or the same number multiplied by the number of
      *> repetitions of any number of successive repeating entries at
      *> higher levels than the repeating entry." (§2002:13.16.61.2 SR26
      *> and §2014:13.18.63.2 SR29 say the same.)
      *> This leg: three operands on an entry that does not repeat.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB506N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb506n1.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-N1.
       REPORT SECTION.
       RD  R-N1 PAGE LIMIT 20 LINES.
       01  DET TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(3) VALUE "AAA" "BBB" "CCC". *> <<
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-N1.
           GENERATE DET.
           TERMINATE R-N1.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
