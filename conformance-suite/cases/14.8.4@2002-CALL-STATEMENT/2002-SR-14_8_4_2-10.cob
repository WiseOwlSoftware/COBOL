      *>--- conformance-case
      *> id: 2002-SR-14_8_4_2-10
      *> rules: [2002-SR-14.8.4.2-10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.4.2 SR10 (CALL statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "AAAAA".
       01 WS-B PIC X(5) VALUE "BBBBB".
       PROCEDURE DIVISION.
           CALL "SUBP" USING BY REFERENCE WS-A
                             BY CONTENT WS-B
           DISPLAY WS-A
           DISPLAY WS-B
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC X(5).
       01 L-B PIC X(5).
       PROCEDURE DIVISION USING L-A L-B.
           MOVE "XXXXX" TO L-A
           MOVE "YYYYY" TO L-B
           EXIT PROGRAM.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
