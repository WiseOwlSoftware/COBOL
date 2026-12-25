      *>--- conformance-case
      *> id: GR-14_8_4_2-p1
      *> rules: [GR-14.8.4.2-p1, GR-14.9.4.4-3, GR-13.4.5.4-2]
      *> accept: {from: 2023}
      *> requires: [A.3-46, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:14.8.4.2 (External items). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2023 new-09 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LG1.
       >>TURN EC-EXTERNAL-DATA-MISMATCH CHECKING ON
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRF ASSIGN TO "pf.dat".
       DATA DIVISION.
       FILE SECTION.
       FD PRF IS EXTERNAL
           LINAGE IS L1 LINES.
       01 PRF-R PIC X(8).
       WORKING-STORAGE SECTION.
       01 L1 PIC 99 EXTERNAL.
       PROCEDURE DIVISION.
       MAIN.
           CALL "LG1S"
               ON EXCEPTION
                   DISPLAY "EXC " FUNCTION TRIM(
                       FUNCTION EXCEPTION-STATUS)
               NOT ON EXCEPTION DISPLAY "NOT-EXC"
           END-CALL
           STOP RUN.
       END PROGRAM LG1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LG1S.
       >>TURN EC-EXTERNAL-DATA-MISMATCH CHECKING ON
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRF ASSIGN TO "pf.dat".
       DATA DIVISION.
       FILE SECTION.
       FD PRF IS EXTERNAL
           LINAGE IS L2 LINES.
       01 PRF-R PIC X(8).
       WORKING-STORAGE SECTION.
       01 L2 PIC 99 EXTERNAL.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "SUB-RAN"
           GOBACK.
       END PROGRAM LG1S.
