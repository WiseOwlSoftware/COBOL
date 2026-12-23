      *>--- conformance-case
      *> id: 2014-SR-8_4_1_2_2-6-2
      *> rules: [2014-SR-8.4.1.2.2-6, 2014-GR-9.4-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.4.1.2.2 SR6 (Subscripts). A refusal: the rule forbids
      *> line 24 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL2363 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r6 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. ADD1F.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
           COMPUTE L-R = L-X + 1
           GOBACK.
       END FUNCTION ADD1F.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALL-USER-FUNCTION-ARG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ADD1F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
           05 E PIC 9(4) OCCURS 3 VALUE 1.
       01 R PIC 9(4).
       01 RE PIC ZZZ9.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION ADD1F (E (ALL))
           MOVE R TO RE
           DISPLAY RE
           STOP RUN.
       END PROGRAM ALL-USER-FUNCTION-ARG.
