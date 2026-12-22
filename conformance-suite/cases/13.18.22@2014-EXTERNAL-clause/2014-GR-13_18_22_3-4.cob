      *>--- conformance-case
      *> id: 2014-GR-13_18_22_3-4
      *> rules: [2014-GR-13.18.22.3-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.22.3 GR4 (EXTERNAL clause). A refusal: the rule
      *> forbids line 16 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL7735 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r18a by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WSA1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC X(4) IS EXTERNAL VALUE "ABCD".
       PROCEDURE DIVISION.
       P1.
           CALL "WSB1".
           DISPLAY "END".
           STOP RUN.
       END PROGRAM WSA1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WSB1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC X(4) IS EXTERNAL.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "SUB".
           GOBACK.
       END PROGRAM WSB1.
