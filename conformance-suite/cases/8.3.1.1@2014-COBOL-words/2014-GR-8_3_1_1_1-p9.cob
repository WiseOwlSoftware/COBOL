      *>--- conformance-case
      *> id: 2014-GR-8_3_1_1_1-p9
      *> rules: [2014-GR-8.3.1.1.1-p9]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.3.1.1.1 p9 (COBOL words). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r27 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> An EXTERNAL item and an EXTERNAL file with no AS phrase are
      *> externalized by their words, without regard to case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XCASE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ExtF ASSIGN TO "xcase.dat".
       DATA DIVISION.
       FILE SECTION.
       FD ExtF IS EXTERNAL.
       01 RA PIC X(3).
       WORKING-STORAGE SECTION.
       01 shared-Item PIC X(3) EXTERNAL.
       PROCEDURE DIVISION.
       M-P.
           MOVE "ABC" TO SHARED-ITEM
           OPEN OUTPUT EXTF
           CALL "XCASEB"
           CLOSE EXTF
           OPEN INPUT EXTF
           READ EXTF
           DISPLAY RA
           CLOSE EXTF
           STOP RUN.
       END PROGRAM XCASE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XCASEB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXTF ASSIGN TO "xcase.dat".
       DATA DIVISION.
       FILE SECTION.
       FD EXTF IS EXTERNAL.
       01 RA PIC X(3).
       WORKING-STORAGE SECTION.
       01 SHARED-ITEM PIC X(3) EXTERNAL.
       PROCEDURE DIVISION.
       M-P.
           DISPLAY SHARED-ITEM
           MOVE "FIL" TO RA
           WRITE RA
           GOBACK.
       END PROGRAM XCASEB.
