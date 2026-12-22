      *>--- conformance-case
      *> id: SR-8_3_2_2-1
      *> rules: [SR-8.3.2.2-1, SR-8.3.2.1-p2, SR-8.3.2.2-p3,
      *>    GR-8.3.2.2.3-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.3.2.2 SR1 (COBOL words). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       >>DEFINE WS-X AS 5
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CVTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC 9 VALUE 3.
       01  WS-X-E PIC X.
       PROCEDURE DIVISION.
       >>IF WS-X = 5
           DISPLAY "CV5"
       >>ELSE
           DISPLAY "CVOTHER"
       >>END-IF
           MOVE WS-X TO WS-X-E
           DISPLAY WS-X-E
           STOP RUN.
