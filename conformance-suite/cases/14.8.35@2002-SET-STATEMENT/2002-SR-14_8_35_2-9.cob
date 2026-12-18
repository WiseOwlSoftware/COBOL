      *>--- conformance-case
      *> id: 2002-SR-14_8_35_2-9
      *> rules: [2002-SR-14.8.35.2-9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.35.2 SR9 (SET statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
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
       MAIN-PARA.
           SET OBJ-A TO NULL
           SET OBJ-B TO OBJ-A
           IF OBJ-B = NULL
               DISPLAY "OBJ-B IS NULL"
           ELSE
               DISPLAY "OBJ-B NOT NULL"
           END-IF
           IF OBJ-A = OBJ-B
               DISPLAY "SAME REFERENCE"
           ELSE
               DISPLAY "DIFFERENT REFERENCE"
           END-IF
           STOP RUN.
