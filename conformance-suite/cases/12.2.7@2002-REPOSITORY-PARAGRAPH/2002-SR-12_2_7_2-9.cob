      *>--- conformance-case
      *> id: 2002-SR-12_2_7_2-9
      *> rules: [2002-SR-12.2.7.2-9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.7.2 SR9 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IFACE1.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
       END METHOD M1.
       END INTERFACE IFACE1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROG1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE IFACE1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE IFACE1.
       PROCEDURE DIVISION.
           SET OBJ TO NULL
           IF OBJ = NULL
               DISPLAY "NULL REF"
           ELSE
               DISPLAY "NOT NULL"
           END-IF
           DISPLAY "IFACE OK"
           STOP RUN.
       END PROGRAM PROG1.
