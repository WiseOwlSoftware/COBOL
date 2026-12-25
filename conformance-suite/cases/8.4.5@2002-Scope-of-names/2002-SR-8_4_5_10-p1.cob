      *>--- conformance-case
      *> id: 2002-SR-8_4_5_10-p1
      *> rules: [2002-SR-8.4.5.10-p1, SR-8.4.6.11-p1,
      *>    2014-SR-8.4.5.10-p1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-8_4_5_10-p1-control
      *>---
      *> §2002:8.4.5.10 p1 (Scope of names). A refusal: the rule forbids
      *> line 26 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL0843 there; a compiler that accepts it fails. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. CNT INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 VAL PIC 9 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS CNT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE CNT.
       PROCEDURE DIVISION.
           INVOKE CNT "NEW" RETURNING OBJ
<<         MOVE 7 TO VAL OF OBJ
           STOP RUN.
       END PROGRAM MAINP.
