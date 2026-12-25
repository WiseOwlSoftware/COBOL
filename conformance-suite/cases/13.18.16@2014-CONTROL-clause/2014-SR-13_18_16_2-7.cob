      *>--- conformance-case
      *> id: 2014-SR-13_18_16_2-7
      *> rules: [SR-13.18.16.3-7, 2014-SR-13.18.16.2-7]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: 2014-SR-13_18_16_2-7-control
      *> requires: [A.4.4, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.16.3 SR7: "Data-name-1 shall not reference a
      *> variable-length group." §2014:13.18.16.2 SR7 says the same.
      *> CG is a variable-length group because a dynamic-capacity table
      *> is subordinate to it (§2023:8.5.1.12). A compiler that looks
      *> for a dynamic-length elementary item only accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTLDCT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "ctldct.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  W-A PIC X VALUE "A".
       01  CG.
           05  CR OCCURS DYNAMIC CAPACITY IN CCAP FROM 1 TO 5.
               10  CX PIC X(3).
       REPORT SECTION.
<<     RD  R1 CONTROL IS CG.
       01  D1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X SOURCE W-A.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
