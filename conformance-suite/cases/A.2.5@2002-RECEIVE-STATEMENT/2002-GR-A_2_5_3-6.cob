      *>--- conformance-case
      *> id: 2002-GR-A_2_5_3-6
      *> rules: [2002-GR-A.2.5.3-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.2.5.3 GR6 (RECEIVE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG PIC X(80).
       COMMUNICATION SECTION.
       CD CD-IN FOR INPUT
           SYMBOLIC QUEUE IS IN-QUEUE
           TEXT LENGTH IS IN-LEN
           STATUS KEY IS IN-STATUS.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "QZ9NOSUCHQ" TO IN-QUEUE
           MOVE "XX" TO IN-STATUS
           RECEIVE CD-IN MESSAGE INTO WS-MSG
               NO DATA CONTINUE
           END-RECEIVE
           DISPLAY IN-STATUS
           STOP RUN.
