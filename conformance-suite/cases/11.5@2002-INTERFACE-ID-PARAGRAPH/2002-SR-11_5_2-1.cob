      *>--- conformance-case
      *> id: 2002-SR-11_5_2-1
      *> rules: [2002-SR-11.5.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.5.2 SR1 (INTERFACE-ID paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IFACE1 AS "MyIface".
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
       END METHOD M1.
       END INTERFACE IFACE1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPGM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE IFACE1 AS "MyIface".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ-REF USAGE OBJECT REFERENCE IFACE1.
       PROCEDURE DIVISION.
           SET OBJ-REF TO NULL
           IF OBJ-REF = NULL
               DISPLAY "INTERFACE AS LITERAL OK"
           ELSE
               DISPLAY "NOT NULL"
           END-IF
           STOP RUN.
       END PROGRAM MAINPGM.
