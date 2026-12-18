      *>--- conformance-case
      *> id: 2002-SR-8_4_2_5_2-2
      *> rules: [2002-SR-8.4.2.5.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.5.2 SR2 (Object-view). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. OVIEW.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 R1 USAGE OBJECT REFERENCE.
000600 01 R2 USAGE OBJECT REFERENCE.
000700 PROCEDURE DIVISION.
000800     SET R1 TO NULL
000900     SET R2 TO R1 AS UNIVERSAL
001000     IF R2 = NULL
001100         DISPLAY "R2 NULL"
001200     ELSE
001300         DISPLAY "R2 NOT NULL"
001400     END-IF
001500     STOP RUN.
