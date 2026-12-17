      *>--- conformance-case
      *> id: 2002-SR-14_8_34_2-5
      *> rules: [2002-SR-14.8.34.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.34.2 SR5 (SEARCH statement). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1964 there; a compiler that accepts it fails.
      *> Placed from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCHALL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL VALUE "123".
           05 ENT OCCURS 3 TIMES INDEXED BY IX.
               10 K PIC 9.
       PROCEDURE DIVISION.
           SEARCH ALL ENT
               AT END DISPLAY "NOT FOUND"
               WHEN K (IX) = 2 DISPLAY "FOUND"
           END-SEARCH
           STOP RUN.
