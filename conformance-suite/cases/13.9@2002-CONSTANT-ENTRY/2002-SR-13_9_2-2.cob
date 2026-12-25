      *>--- conformance-case
      *> id: 2002-SR-13_9_2-2
      *> rules: [2002-SR-13.9.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:13.9.2 SR2 (Constant entry). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> The picture of WS-ED has two repetitions, each a constant-name:
      *> it is Z(3).9(2). Fails if the first of them alone is served.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONST1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NUM-X PIC X(5).
       01 WIDTH-C CONSTANT AS 5.
       01 GREETING CONSTANT AS "HELLO".
       01 WS-NAME PIC X(WIDTH-C) VALUE GREETING.
       01 WS-NUM PIC 9(WIDTH-C) VALUE WIDTH-C.
       01 K3 CONSTANT AS 3.
       01 K2 CONSTANT AS 2.
       01 WS-ED PIC Z(K3).9(K2).
       PROCEDURE DIVISION.
           DISPLAY WS-NAME
           MOVE WS-NUM TO WS-NUM-X
           DISPLAY WS-NUM-X
           DISPLAY GREETING
           MOVE 12.5 TO WS-ED
           DISPLAY "[" WS-ED "]"
           STOP RUN.
