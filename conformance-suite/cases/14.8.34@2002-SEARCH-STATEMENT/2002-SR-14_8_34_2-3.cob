      *>--- conformance-case
      *> id: 2002-SR-14_8_34_2-3
      *> rules: [2002-SR-14.8.34.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.34.2 SR3 (SEARCH statement). A refusal: the rule
      *> forbids line 14 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2325 there; a compiler that accepts it fails.
      *> Placed from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCHV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ELT PIC X OCCURS 3 TIMES INDEXED BY IX.
       01 CNT PIC 9V9.
       01 CNI PIC 99.
       PROCEDURE DIVISION.
           MOVE "ABC" TO TBL
           SET IX TO 1
           MOVE 1 TO CNT
           MOVE 1 TO CNI
           SEARCH ELT VARYING CNT
               AT END DISPLAY "NOT FOUND"
               WHEN ELT(IX) = "B" DISPLAY "FOUND"
           END-SEARCH
           STOP RUN.
