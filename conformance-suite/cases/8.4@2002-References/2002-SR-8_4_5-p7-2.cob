      *>--- conformance-case
      *> id: 2002-SR-8_4_5-p7-2
      *> rules: [2002-SR-8.4.5-p7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.5 p7 (References). A refusal: the rule forbids line
      *> 15 of the program below, and WiseOwl refuses it at 2002 with
      *> COBOL6170 there; a compiler that accepts it fails. Placed from
      *> written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MCNT PIC 9(4).
       COMMUNICATION SECTION.
       CD CDIN FOR INPUT
           MESSAGE COUNT IS MCNT.
       PROCEDURE DIVISION.
           CALL "INNERP"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       PROCEDURE DIVISION.
           ACCEPT CDIN MESSAGE COUNT
           EXIT PROGRAM.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
