      *>--- conformance-case
      *> id: 2002-SR-8_4_2_2_2-11
      *> rules: [2002-SR-8.4.2.2.2-11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.2.2 SR11 (Function-identifier). A refusal: the rule
      *> forbids line 23 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2470 there; a compiler that accepts it fails.
      *> Placed from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DOUBLEIT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 ARG1 PIC 9(4).
       01 RES PIC 9(5).
       PROCEDURE DIVISION USING ARG1 RETURNING RES.
           COMPUTE RES = ARG1 * 2
           GOBACK.
       END FUNCTION DOUBLEIT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION DOUBLEIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(4) VALUE 21.
       01 WS-X PIC X(4) VALUE "0021".
       01 WS-R PIC 9(5).
       PROCEDURE DIVISION.
           MOVE FUNCTION DOUBLEIT(WS-X) TO WS-R
           DISPLAY WS-R
           STOP RUN.
       END PROGRAM MAINPROG.
