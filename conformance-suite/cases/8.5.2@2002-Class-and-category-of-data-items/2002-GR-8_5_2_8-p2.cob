      *>--- conformance-case
      *> id: 2002-GR-8_5_2_8-p2
      *> rules: [2002-GR-8.5.2.8-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2.8 p2 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the confirmation pass's
      *> redraft (WEAK original) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEDTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ED1 PICTURE NNBNN.
       01  ED2 PICTURE N/N0N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE N"ABCD" TO ED1
           IF ED1 = N"AB CD"
               DISPLAY "ED1 OK"
           ELSE
               DISPLAY "ED1 BAD"
           END-IF
           MOVE N"XYZ" TO ED2
           IF ED2 = N"X/Y0Z"
               DISPLAY "ED2 OK"
           ELSE
               DISPLAY "ED2 BAD"
           END-IF
           STOP RUN.
