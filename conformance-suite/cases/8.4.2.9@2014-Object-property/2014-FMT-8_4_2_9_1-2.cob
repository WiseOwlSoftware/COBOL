      *>--- conformance-case
      *> id: 2014-FMT-8_4_2_9_1-2
      *> rules: [2014-FMT-8.4.2.9.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.4.2.9.1 (Object property). A refusal: the rule forbids
      *> line 15 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL0843 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r45 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRPM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PRPC
           PROPERTY PP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PRPC.
       01 W PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE PRPC "NEW" RETURNING O.
           MOVE PP IN O TO W.
           DISPLAY W.
           STOP RUN.
       END PROGRAM PRPM.
       IDENTIFICATION DIVISION.
       CLASS-ID. PRPC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP PIC X(4) VALUE "prop" PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PRPC.
