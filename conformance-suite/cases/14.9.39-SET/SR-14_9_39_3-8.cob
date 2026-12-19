      *>--- conformance-case
      *> id: SR-14_9_39_3-8
      *> rules: [SR-14.9.39.3-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.39.3 SR8 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SETOBJ.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 OBJ-A USAGE OBJECT REFERENCE.
000600 01 OBJ-B USAGE OBJECT REFERENCE.
000700 PROCEDURE DIVISION.
000800     SET OBJ-A TO NULL
000900     SET OBJ-B TO OBJ-A
001000     IF OBJ-B = NULL
001100         DISPLAY "B IS NULL"
001200     ELSE
001300         DISPLAY "B NOT NULL"
001400     END-IF
001500     IF OBJ-B = OBJ-A
001600         DISPLAY "B EQUALS A"
001700     ELSE
001800         DISPLAY "B DIFFERS"
001900     END-IF
002000     STOP RUN.
