      *>--- conformance-case
      *> id: 2002-SR-14_8_32_2-1
      *> rules: [2002-SR-14.8.32.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.32.2 SR1 (RETURN statement). A refusal: the rule
      *> forbids line 24 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL6827 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SORT-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-REC PIC X(5).
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SORT-FILE ON ASCENDING KEY SORT-REC
               INPUT PROCEDURE IS IN-PARA
               OUTPUT PROCEDURE IS OUT-PARA.
           STOP RUN.
       IN-PARA.
           MOVE "HELLO" TO SORT-REC.
           RELEASE SORT-REC.
       OUT-PARA.
           RETURN SORT-FILE INTO SORT-REC
               AT END MOVE "Y" TO WS-EOF
           END-RETURN.
