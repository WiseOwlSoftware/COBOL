      *>--- conformance-case
      *> id: 2002-SR-14_8_2_2-3-legal
      *> rules: [2002-SR-14.8.2.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.2.2 SR3 (ADD statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. ADDLIT.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 X PIC 9(3) VALUE 10.
000600 01 Y PIC 9(3) VALUE 0.
000700 01 Z PIC S9(3)V9 VALUE 0.
       01  X-E PIC ZZ9.
       01  Y-E PIC ZZ9.
000800 PROCEDURE DIVISION.
000900     ADD 2 3 TO X.
           MOVE X TO X-E
001000     DISPLAY X-E.
001100     ADD 4 6 GIVING Y.
           MOVE Y TO Y-E
001200     DISPLAY Y-E.
001300     ADD -1.5 +3 GIVING Z.
001400     IF Z = 1.5
001500         DISPLAY "Z OK"
001600     ELSE
001700         DISPLAY "Z BAD"
001800     END-IF.
001900     STOP RUN.
