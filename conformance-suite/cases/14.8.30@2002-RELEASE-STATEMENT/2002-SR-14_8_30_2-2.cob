      *>--- conformance-case
      *> id: 2002-SR-14_8_30_2-2
      *> rules: [2002-SR-14.8.30.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.30.2 SR2 (RELEASE statement). A refusal: the rule
      *> forbids line 21 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL6827 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD SORT-FILE.
       01 SORT-REC.
          05 SORT-KEY PIC X(10).
       WORKING-STORAGE SECTION.
       01 WS-REC PIC X(10) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SORT-FILE ON ASCENDING KEY SORT-KEY
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           STOP RUN.
       IN-PROC.
           RELEASE SORT-REC FROM SORT-REC.
       OUT-PROC.
           RETURN SORT-FILE AT END CONTINUE END-RETURN.
