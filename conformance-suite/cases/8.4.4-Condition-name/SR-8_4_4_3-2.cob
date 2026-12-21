      *>--- conformance-case
      *> id: SR-8_4_4_3-2
      *> rules: [SR-8.4.4.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.4.3 SR2 (Condition-name). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. QCOND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP-A.
          05 ENT OCCURS 3 TIMES.
             10 FLAG-X PIC X.
                88 IS-YES VALUE "Y".
       01 GRP-B.
          05 ENT OCCURS 3 TIMES.
             10 FLAG-X PIC X.
                88 IS-YES VALUE "Y".
       PROCEDURE DIVISION.
           MOVE ALL "N" TO GRP-A
           MOVE ALL "N" TO GRP-B
           MOVE "Y" TO FLAG-X OF GRP-A (2)
           IF IS-YES OF GRP-A (2)
              DISPLAY "A2 YES"
           ELSE
              DISPLAY "A2 NO"
           END-IF
           IF IS-YES OF GRP-B (2)
              DISPLAY "B2 YES"
           ELSE
              DISPLAY "B2 NO"
           END-IF
           IF IS-YES OF FLAG-X OF ENT OF GRP-A (1)
              DISPLAY "A1 YES"
           ELSE
              DISPLAY "A1 NO"
           END-IF
           SET IS-YES OF ENT OF GRP-B (3) TO TRUE
           DISPLAY GRP-B
           STOP RUN.
