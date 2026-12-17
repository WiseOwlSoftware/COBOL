      *>--- conformance-case
      *> id: 2002-SR-14_8_34_2-1
      *> rules: [2002-SR-14.8.34.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.34.2 SR1 (SEARCH statement). A refusal: the rule
      *> forbids line 14 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2075 there; a compiler that accepts it fails.
      *> Placed from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCH1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
           05 ENT PIC X OCCURS 3 TIMES.
       01 TBL2.
           05 ENT2 PIC X OCCURS 3 TIMES INDEXED BY IX.
       01 FLG PIC X VALUE "Y".
       PROCEDURE DIVISION.
           MOVE "ABC" TO TBL
           MOVE "ABC" TO TBL2
           SET IX TO 1
           SEARCH ENT
               AT END DISPLAY "END"
               WHEN FLG = "Y" DISPLAY "FOUND"
           END-SEARCH
           STOP RUN.
