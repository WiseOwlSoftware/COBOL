      *>--- conformance-case
      *> id: SR-8_4_3_5_3-1
      *> rules: [SR-8.4.3.5.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.5.3 SR1 (Object-view). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OVIEW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ1 USAGE OBJECT REFERENCE.
       01 OBJ2 USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           SET OBJ1 TO NULL
           SET OBJ2 TO OBJ1 AS UNIVERSAL
           IF OBJ2 = NULL
               DISPLAY "NULL VIEW"
           ELSE
               DISPLAY "NOT NULL"
           END-IF
           STOP RUN.
