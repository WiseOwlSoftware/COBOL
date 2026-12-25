      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1_1_11-p2
      *> rules: [2002-GR-8.8.4.1.1.11-p2, 2014-SR-8.8.4.1.1-9,
      *>    2014-SR-8.8.4.1.1.2-5, 2014-GR-8.8.4.1.1.11-p2,
      *>    2002-SR-8.8.4.1.1-9, GR-8.8.4.2.1-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.8.4.1.1.11 p2 (Relation conditions). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBJCMP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ-1 USAGE OBJECT REFERENCE.
       01 OBJ-2 USAGE OBJECT REFERENCE.
       01 OBJ-3 USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           INVOKE BASE "New" RETURNING OBJ-1
           SET OBJ-2 TO OBJ-1
           INVOKE BASE "New" RETURNING OBJ-3
           IF OBJ-1 = OBJ-2
               DISPLAY "SAME"
           ELSE
               DISPLAY "NOT SAME"
           END-IF
           IF OBJ-1 = OBJ-3
               DISPLAY "SAME"
           ELSE
               DISPLAY "NOT SAME"
           END-IF
           STOP RUN.
