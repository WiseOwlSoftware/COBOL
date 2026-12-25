      *>--- conformance-case
      *> id: pb7033_global_report_scope_85
      *> rules: [1985-GR-X.4.4.1-p1, 1985-GR-X.4.4.4-1,
      *>    1985-GR-X.4.6.4-1, 1985-SR-X.4.6.3-1]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:X.4.4.1 p1: "the report description entry in the Report
      *> Section determines whether a report-name is a local name or a
      *> global name": RPT-1 is described with IS GLOBAL, so PB7033-RB,
      *> contained in PB7033-RA, names it in INITIATE and TERMINATE
      *> without describing it. §1985:X.4.4.4 GR1: "If the report
      *> description entry contains the GLOBAL clause, the special
      *> registers LINE-COUNTER and PAGE-COUNTER are global names", so
      *> PB7033-RB reads them. §1985:XIII.4.4.4 GR1 (INITIATE) sets
      *> LINE-COUNTER to zero and PAGE-COUNTER to one.
      *> Each counter is moved to a numeric item and then to an
      *> alphanumeric item before it is displayed, so no device form of
      *> a numeric item is read.
      *> The legs fail if RB cannot name the report or the counters, or
      *> if RB reads counters other than those INITIATE set: the lines
      *> "RB LINE 00" and "RB PAGE 1".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7033-RA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB7033R1".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT-1.
       REPORT SECTION.
       RD  RPT-1 IS GLOBAL.
       01  DET-LINE TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           CALL "PB7033-RB".
           CLOSE RPT-FILE.
           DISPLAY "RA DONE".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7033-RB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LN-N PIC 99.
       01  LN-OUT PIC XX.
       01  PG-N PIC 9.
       01  PG-OUT PIC X.
       PROCEDURE DIVISION.
       RB-PARA.
           INITIATE RPT-1.
           MOVE LINE-COUNTER TO LN-N.
           MOVE LN-N TO LN-OUT.
           MOVE PAGE-COUNTER TO PG-N.
           MOVE PG-N TO PG-OUT.
           DISPLAY "RB LINE " LN-OUT.
           DISPLAY "RB PAGE " PG-OUT.
           TERMINATE RPT-1.
           EXIT PROGRAM.
       END PROGRAM PB7033-RB.
       END PROGRAM PB7033-RA.
