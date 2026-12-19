      *>--- conformance-case
      *> id: SR-14_9_39_3-9
      *> rules: [SR-14.9.39.3-9]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.39.3 SR9 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETOBJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ-A USAGE OBJECT REFERENCE.
       01 OBJ-B USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           SET OBJ-A TO NULL
           SET OBJ-B TO OBJ-A
           IF OBJ-B = NULL
              DISPLAY "B IS NULL"
           ELSE
              DISPLAY "B NOT NULL"
           END-IF
           IF OBJ-A = OBJ-B
              DISPLAY "A EQUALS B"
           ELSE
              DISPLAY "A DIFFERS FROM B"
           END-IF
           STOP RUN.
