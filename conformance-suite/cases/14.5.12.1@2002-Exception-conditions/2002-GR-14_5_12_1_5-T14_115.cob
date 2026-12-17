      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_115
      *> rules: [2002-GR-14.5.12.1.5-T14.115]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 115 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECNOTAL.
       >>TURN EC-STORAGE-NOT-ALLOC CHECKING ON
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P1 USAGE POINTER.
       01 P2 USAGE POINTER.
       PROCEDURE DIVISION.
       DECLARATIVES.
       NOT-ALLOC SECTION.
           USE AFTER EXCEPTION CONDITION EC-STORAGE-NOT-ALLOC.
           DISPLAY "NOT ALLOCATED"
           STOP RUN.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
           ALLOCATE 10 CHARACTERS RETURNING P1
           SET P2 TO P1
           FREE P1
           DISPLAY "FREED"
           FREE P2
           DISPLAY "NOT REACHED"
           STOP RUN.
