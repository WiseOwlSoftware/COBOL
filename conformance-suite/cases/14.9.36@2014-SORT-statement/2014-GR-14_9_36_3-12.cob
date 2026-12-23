      *>--- conformance-case
      *> id: 2014-GR-14_9_36_3-12
      *> rules: [2014-GR-14.9.36.3-12]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.36.3 GR12 (SORT statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR12D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "SW.TMP".
           SELECT U ASSIGN TO "U.DAT".
       DATA DIVISION.
       FILE SECTION.
       SD SW RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS
           DEPENDING ON WL.
       01 SR.
          05 SK PIC XX.
          05 SX PIC X(4).
       FD U RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS
           DEPENDING ON UL.
       01 UR PIC X(6).
       WORKING-STORAGE SECTION.
       01 WL PIC 9.
       01 UL PIC 9.
       01 WX PIC X.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT U.
           MOVE 3 TO UL. MOVE "BBB" TO UR. WRITE UR.
           MOVE 5 TO UL. MOVE "AAAAA" TO UR. WRITE UR.
           CLOSE U.
           MOVE 6 TO WL.
           SORT SW ASCENDING KEY SK USING U OUTPUT PROCEDURE SHOW.
           STOP RUN.
       SHOW.
           PERFORM 2 TIMES
               RETURN SW AT END CONTINUE NOT AT END MOVE WL TO WX
                   DISPLAY WX
               END-RETURN
           END-PERFORM.
