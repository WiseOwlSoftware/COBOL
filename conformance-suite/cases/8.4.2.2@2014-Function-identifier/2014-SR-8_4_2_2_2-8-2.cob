      *>--- conformance-case
      *> id: 2014-SR-8_4_2_2_2-8-2
      *> rules: [2014-SR-8.4.2.2.2-8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.4.2.2.2 SR8 (Function-identifier). A refusal: the rule
      *> forbids line 24 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1639 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r6 by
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
       PROGRAM-ID. ARG-CONDITION-NAME.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ADD1F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F PIC 9(4) VALUE 1.
           88 CN VALUE 1.
       01 R PIC 9(4).
       01 RE PIC ZZZ9.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION ADD1F (CN)
           MOVE R TO RE
           DISPLAY RE
           STOP RUN.
       END PROGRAM ARG-CONDITION-NAME.
