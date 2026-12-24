      *>--- conformance-case
      *> id: 2002-SR-13_16_60_2-4
      *> rules: [2002-SR-13.16.60.2-4, 2014-SR-13.18.62.2-5]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *>---
      *> §2002:13.16.60.2 SR4 (VALIDATE-STATUS clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSTAT2W.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IN-REC.
          05 AMT      PIC 9(3).
       01 FLAGS.
          05 AMT-OK   PIC X
                      VALIDATE-STATUS IS "Y" WHEN NO ERROR
                      FOR AMT OF IN-REC.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "N" TO AMT-OK
           MOVE "123" TO IN-REC
           VALIDATE IN-REC
           DISPLAY "AMT " AMT-OK
           STOP RUN.
