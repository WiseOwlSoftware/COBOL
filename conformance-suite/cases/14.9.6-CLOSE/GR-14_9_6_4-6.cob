      *>--- conformance-case
      *> id: GR-14_9_6_4-6
      *> rules: [GR-14.9.6.4-6, 2014-FMT-12.4.4.1, 2014-GR-14.9.6.3-6,
      *>    FMT-12.4.5.1, GR-14.9.6.4-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.6.4 GR6 (CLOSE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLOSEOPT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL OPT-FILE ASSIGN TO "NOSUCHFL.DAT"
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  OPT-FILE.
       01  OPT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
           OPEN INPUT OPT-FILE
           DISPLAY "OPEN " WS-STAT
           READ OPT-FILE
               AT END DISPLAY "AT END"
           END-READ
           DISPLAY "READ " WS-STAT
           CLOSE OPT-FILE
           DISPLAY "CLOSE " WS-STAT
           OPEN INPUT OPT-FILE
           DISPLAY "REOPEN " WS-STAT
           CLOSE OPT-FILE
           DISPLAY "CLOSE2 " WS-STAT
           STOP RUN.
