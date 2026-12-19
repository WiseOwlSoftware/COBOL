      *>--- conformance-case
      *> id: 2002-SR-13_16_55_2-1-legal
      *> rules: [2002-SR-13.16.55.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.55.2 SR1 (TYPE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG: Valid
      *> SAME AS inside T-REC (refs WS-CODE, not MY-REC). But DISPLAY
      *> WS-LEN shows an unedited numeric item (PIC 9), which the
      *> portability rules forbid; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPESAME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-CODE        PIC X(3).
       01  T-REC          TYPEDEF.
           05  T-A        PIC X(2).
           05  T-B        SAME AS WS-CODE.
       01  MY-REC         TYPE T-REC.
       01  WS-LEN         PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AB" TO T-A OF MY-REC
           MOVE "XYZ" TO T-B OF MY-REC
           DISPLAY MY-REC
           DISPLAY T-B OF MY-REC
           MOVE FUNCTION LENGTH (MY-REC) TO WS-LEN
           DISPLAY WS-LEN
           STOP RUN.
