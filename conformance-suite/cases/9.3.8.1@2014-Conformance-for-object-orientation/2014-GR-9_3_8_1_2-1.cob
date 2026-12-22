      *>--- conformance-case
      *> id: 2014-GR-9_3_8_1_2-1
      *> rules: [2014-GR-9.3.8.1.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:9.3.8.1.2 GR1 (Conformance for object orientation). A
      *> refusal: the rule forbids line 29 of the program below, and
      *> WiseOwl refuses it at 2014 with COBOL0829 there; a compiler
      *> that accepts it fails. Placed from written and run by
      *> inventory-2014 r8 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. BA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X.
       01 Q PIC X.
       PROCEDURE DIVISION USING P Q.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS BA.
       IDENTIFICATION DIVISION.
       CLASS-ID. SB INHERITS FROM BA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X.
       01 Q PIC X.
       PROCEDURE DIVISION USING P.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS SB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S16CT.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM S16CT.
