      *>--- conformance-case
      *> id: 2002-GR-13_16_38_3-18
      *> rules: [2002-GR-13.16.38.3-18]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.3 GR18 (PICTURE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALPIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REC.
          05 WS-NUM    PIC 9(3).
          05 WS-ALPHA  PIC A(3).
       01 WS-STATUS.
          05 WS-ST1    PIC X
             VALIDATE-STATUS IS "E" WHEN ERROR
             ON FORMAT FOR WS-NUM.
          05 WS-ST2    PIC X
             VALIDATE-STATUS IS "N" WHEN NO ERROR
             ON FORMAT FOR WS-ALPHA.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "12AABC" TO WS-REC
           VALIDATE WS-REC
           DISPLAY "NUM:" WS-ST1
           DISPLAY "ALPHA:" WS-ST2
           STOP RUN.
