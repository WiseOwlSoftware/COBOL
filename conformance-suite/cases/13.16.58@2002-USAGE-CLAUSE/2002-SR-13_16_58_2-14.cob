      *>--- conformance-case
      *> id: 2002-SR-13_16_58_2-14
      *> rules: [2002-SR-13.16.58.2-14]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR14 (USAGE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. OBJREF1.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  WS-OBJ USAGE OBJECT REFERENCE.
000600 PROCEDURE DIVISION.
000700     SET WS-OBJ TO NULL
000800     IF WS-OBJ = NULL
000900         DISPLAY "NULL"
001000     ELSE
001100         DISPLAY "NOT NULL"
001200     END-IF
001300     STOP RUN.
