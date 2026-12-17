      *>--- conformance-case
      *> id: 2002-SR-14_8_35_2-7
      *> rules: [2002-SR-14.8.35.2-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.35.2 SR7 (SET statement). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2049 there; a compiler that accepts it fails.
      *> Placed from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FLAG PIC X VALUE "Y".
           88 FLAG-ON VALUE "Y".
       PROCEDURE DIVISION.
           SET FLAG-ON TO FALSE
           DISPLAY FLAG
           STOP RUN.
