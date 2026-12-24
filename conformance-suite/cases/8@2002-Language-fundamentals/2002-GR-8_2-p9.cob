      *>--- conformance-case
      *> id: 2002-GR-8_2-p9
      *> rules: [2002-GR-8.2-p9]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:8.2 p9 (Language fundamentals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCMAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-SUB-DATE   PIC X(50) VALUE SPACES.
       01  WS-AFTER-DATE PIC X(50) VALUE SPACES.
       PROCEDURE DIVISION.
           SET LOCALE LC_ALL TO SYSTEM-DEFAULT
           CALL "LOCSUB" USING WS-SUB-DATE
           MOVE FUNCTION LOCALE-DATE("20020115") TO WS-AFTER-DATE
           IF WS-AFTER-DATE = WS-SUB-DATE
               DISPLAY "SWITCH KEPT"
           ELSE
               DISPLAY "SWITCH LOST"
           END-IF
           STOP RUN.
       END PROGRAM LOCMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCSUB.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-DATE       PIC X(50).
       PROCEDURE DIVISION USING LK-DATE.
           SET LOCALE LC_ALL TO USER-DEFAULT
           MOVE FUNCTION LOCALE-DATE("20020115") TO LK-DATE
           EXIT PROGRAM.
       END PROGRAM LOCSUB.
