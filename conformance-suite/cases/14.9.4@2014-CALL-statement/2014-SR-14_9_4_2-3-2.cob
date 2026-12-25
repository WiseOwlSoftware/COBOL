      *>--- conformance-case
      *> id: 2014-SR-14_9_4_2-3-2
      *> rules: [2014-SR-14.9.4.2-3, 2002-SR-14.8.4.2-3, SR-14.9.4.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-14_9_4_2-3-2-ok
      *> source-format: fixed
      *>---
      *> §2014:14.9.4.2 SR3 (CALL statement). A refusal: the rule
      *> forbids line 23 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1678 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r19 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. CSR3 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS CSR3.
       IDENTIFICATION DIVISION.
       OBJECT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "sr3f.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 OBJ-R PIC X(4).
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F
           MOVE "data" TO OBJ-R
<<         CALL "SUB" USING BY REFERENCE OBJ-R
           CLOSE F
           GOBACK.
       END METHOD M1.
       END OBJECT.
       END CLASS CSR3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR3P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CSR3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE CSR3.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE CSR3 "NEW" RETURNING O
           INVOKE O "M1"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM SR3P.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(4).
       PROCEDURE DIVISION USING L.
       S1.
           DISPLAY "IN SUB"
           GOBACK.
       END PROGRAM SUB.
