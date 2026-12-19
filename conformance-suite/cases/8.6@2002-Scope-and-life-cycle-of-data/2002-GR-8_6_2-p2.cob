      *>--- conformance-case
      *> id: 2002-GR-8_6_2-p2
      *> rules: [2002-GR-8.6.2-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.6.2 p2 (Scope and life cycle of data). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SHARED-REC EXTERNAL.
          05 SH-A PIC X(5).
          05 SH-B PIC 9(3).
       01 LOCAL-REC PIC X(5) VALUE "MAIN ".
       01  SH-B-E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE "AAAAA" TO SH-A
           MOVE 1 TO SH-B
           CALL "SUBP"
           DISPLAY SH-A
           MOVE SH-B TO SH-B-E
           DISPLAY SH-B-E
           DISPLAY LOCAL-REC
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SHARED-REC EXTERNAL.
          05 SH-A PIC X(5).
          05 SH-B PIC 9(3).
       01 LOCAL-REC PIC X(5) VALUE "SUB  ".
       PROCEDURE DIVISION.
           ADD 41 TO SH-B
           MOVE "BBBBB" TO SH-A
           MOVE "XXXXX" TO LOCAL-REC
           GOBACK.
       END PROGRAM SUBP.
