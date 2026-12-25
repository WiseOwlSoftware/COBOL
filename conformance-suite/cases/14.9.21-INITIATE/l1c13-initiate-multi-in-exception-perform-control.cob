      *>--- conformance-case
      *> id: l1c13-initiate-multi-in-exception-perform-control
      *> rules: [SR-14.9.21.3-3]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of
      *> l1c13-initiate-multi-in-exception-perform:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C13D-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-A ASSIGN TO "L1C13D-A.RPT".
           SELECT F-B ASSIGN TO "L1C13D-B.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD F-A REPORT IS R-A.
       FD F-B REPORT IS R-B.
       REPORT SECTION.
       RD R-A.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(8) VALUE "A-DETAIL".
       RD R-B.
       01 DET-B TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(8) VALUE "B-DETAIL".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F-A F-B.
           PERFORM
               INITIATE R-A
           WHEN EC-REPORT-ACTIVE
               CONTINUE
           END-PERFORM.
           TERMINATE R-A.
           CLOSE F-A F-B.
           DISPLAY "OK"
           STOP RUN.
