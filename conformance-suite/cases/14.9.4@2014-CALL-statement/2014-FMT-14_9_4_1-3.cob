      *>--- conformance-case
      *> id: 2014-FMT-14_9_4_1-3
      *> rules: [2014-FMT-14.9.4.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.4.1 (CALL statement). A refusal: the rule forbids
      *> line 23 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL2269 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r45 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2014:14.9.4.1 - Format 3 (program-prototype) prints only
      *> ON EXCEPTION and NOT ON EXCEPTION; ON OVERFLOW is Format 1.
      *> The literal-1 AS program-prototype-name-1 form. Refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N1SUA IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC X(3).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM N1SUA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N1OVA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM N1SUA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "N1SUA" AS N1SUA USING X
               ON OVERFLOW DISPLAY "NOT FOUND"
           END-CALL
           DISPLAY "END"
           STOP RUN.
       END PROGRAM N1OVA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N1SUA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC X(3).
       PROCEDURE DIVISION USING L-X.
       P1.
           DISPLAY "SUB " L-X.
       END PROGRAM N1SUA.
