      *>--- conformance-case
      *> id: FMT-8_4_4_2
      *> rules: [FMT-8.4.4.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.4.2 (Condition-name). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNDTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP-A.
          05 ENTRY-A OCCURS 3 TIMES.
             10 CODE-X PIC X.
                88 IS-YES VALUE "Y".
       01 GRP-B.
          05 CODE-X PIC X.
             88 IS-YES VALUE "Y".
       PROCEDURE DIVISION.
           MOVE "NYN" TO GRP-A
           MOVE "N" TO CODE-X OF GRP-B
           IF IS-YES OF CODE-X OF GRP-A (2)
              DISPLAY "A2 YES"
           ELSE
              DISPLAY "A2 NO"
           END-IF
           IF IS-YES OF GRP-A (1)
              DISPLAY "A1 YES"
           ELSE
              DISPLAY "A1 NO"
           END-IF
           IF IS-YES OF GRP-B
              DISPLAY "B YES"
           ELSE
              DISPLAY "B NO"
           END-IF
           SET IS-YES OF GRP-B TO TRUE
           IF IS-YES OF CODE-X OF GRP-B
              DISPLAY "B YES"
           ELSE
              DISPLAY "B NO"
           END-IF
           STOP RUN.
