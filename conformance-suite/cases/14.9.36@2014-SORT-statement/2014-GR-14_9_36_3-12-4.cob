      *>--- conformance-case
      *> id: 2014-GR-14_9_36_3-12-4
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
      *> 2014:14.9.36.3 GR12 b): the size of a released record is its
      *> size when read, whatever the DEPENDING ON item of the OCCURS
      *> clause of the SD record holds (WL is 1, sizes are 6 and 3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR12O.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "SW.TMP".
           SELECT U ASSIGN TO "U.DAT".
           SELECT G ASSIGN TO "G.DAT".
       DATA DIVISION.
       FILE SECTION.
       SD SW RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS.
       01 SR.
          05 SK PIC XX.
          05 ST PIC X OCCURS 0 TO 4 DEPENDING ON WL.
       FD U RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS
           DEPENDING ON UL.
       01 UR PIC X(6).
       FD G RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS
           DEPENDING ON GL.
       01 GR PIC X(6).
       WORKING-STORAGE SECTION.
       01 WL PIC 9.
       01 UL PIC 9.
       01 GL PIC 9.
       01 GX PIC X.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT U.
           MOVE 3 TO UL. MOVE "BBb" TO UR. WRITE UR.
           MOVE 6 TO UL. MOVE "AAaaaa" TO UR. WRITE UR.
           CLOSE U.
           MOVE 1 TO WL.
           SORT SW ASCENDING KEY SK USING U GIVING G.
           OPEN INPUT G.
           PERFORM 2 TIMES
             MOVE SPACES TO GR
             READ G AT END DISPLAY "EOF" NOT AT END
                 MOVE GL TO GX DISPLAY GX " " GR (1:GL) "."
             END-READ
           END-PERFORM.
           CLOSE G.
           STOP RUN.
