      *>--- conformance-case
      *> id: SR-14_9_21_3-2
      *> rules: [SR-14.9.21.3-2]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.21.3 SR2 (INITIATE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Corrected by hand: the report is global only when its RD says
      *> so: "If GLOBAL is specified, report-name-1 and all its
      *> constituent report groups ... are global" (§2023:13.14.4 GR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERPRG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE IS GLOBAL
           REPORT IS RPT1.
       REPORT SECTION.
       RD  RPT1 IS GLOBAL.
       01  DTL TYPE IS DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           CALL "INNERPRG"
           CLOSE RPT-FILE
           DISPLAY "DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERPRG.
       PROCEDURE DIVISION.
       INNER-PARA.
           INITIATE RPT1
           DISPLAY "INITIATED"
           TERMINATE RPT1
           DISPLAY "TERMINATED"
           GOBACK.
       END PROGRAM INNERPRG.
       END PROGRAM OUTERPRG.
