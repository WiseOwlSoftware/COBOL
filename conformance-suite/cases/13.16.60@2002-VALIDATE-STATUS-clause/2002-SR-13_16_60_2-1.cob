      *>--- conformance-case
      *> id: 2002-SR-13_16_60_2-1
      *> rules: [2002-SR-13.16.60.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.60.2 SR1 (VALIDATE-STATUS clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSTAT1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IN-REC.
          05 AMT      PIC 9(3).
       01 STAT-REC.
          05 AMT-STAT PIC X
             VALIDATE-STATUS IS "E" WHEN ERROR FOR AMT.
          05 AMT-NUM  PIC 9
             VALIDATE-STATUS IS 7 WHEN ERROR FOR AMT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABC" TO IN-REC
           MOVE SPACE TO AMT-STAT
           MOVE 0 TO AMT-NUM
           VALIDATE IN-REC
           DISPLAY "STAT=" AMT-STAT
           DISPLAY "NUM=" AMT-NUM
           STOP RUN.
