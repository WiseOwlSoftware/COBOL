      *>--- conformance-case
      *> id: 2002-SR-13_14_2-18
      *> rules: [2002-SR-13.14.2-18]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR18 (Data description entry). A refusal: the
      *> rule forbids line 6 of the program below, and WiseOwl refuses
      *> it at 2002 with COBOL9097 there; a compiler that accepts it
      *> fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PWTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FLAG PIC X VALUE "Y".
       01 ITEM PIC X VALUE "A" PRESENT WHEN FLAG = "Y".
       PROCEDURE DIVISION.
           DISPLAY ITEM.
           STOP RUN.
