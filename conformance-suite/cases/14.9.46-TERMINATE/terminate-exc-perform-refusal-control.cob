      *>--- conformance-case
      *> id: terminate-exc-perform-refusal-control
      *> rules: [SR-14.9.46.3-3]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The legal twin of a TERMINATE naming two reports in an
      *> exception-checking PERFORM (ISO 14.9.46.3 SR3): two TERMINATE
      *> statements of one report each.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4TREOK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTA ASSIGN TO "C4TREOKA.RPT".
           SELECT RPTB ASSIGN TO "C4TREOKB.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD RPTA REPORT IS R-A.
       FD RPTB REPORT IS R-B.
       REPORT SECTION.
       RD R-A.
       01 DA TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "DA".
       RD R-B.
       01 DB TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "DB".
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT RPTA RPTB.
           INITIATE R-A.
           INITIATE R-B.
           PERFORM
               TERMINATE R-A
               TERMINATE R-B
             WHEN EC-REPORT
               DISPLAY "EX"
           END-PERFORM.
           CLOSE RPTA RPTB.
           DISPLAY "OK".
           STOP RUN.
