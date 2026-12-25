      *>--- conformance-case
      *> id: use-statement-modes-with-and-without-global-85
      *> rules: [1985-FMT-X.5.5.2]
      *> accept: [85]
      *> requires: [A.3-32, A.3-36]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.8.4 GR5: "If INPUT is specified, the associated
      *> procedure is executed when the condition described in the USE
      *> statement occurs for any file open in the input mode"
      *> USE without GLOBAL ON INPUT, USE GLOBAL ... OUTPUT without
      *> STANDARD and ON, USE without GLOBAL ON I-O, with EXCEPTION and
      *> ERROR. Each statement that follows causes a condition that is
      *> no critical error and has no phrase of its own for it: a WRITE
      *> of a relative record number that exists in the output mode
      *> (22), a READ of one that does not exist in the i-o mode (23)
      *> and in the input mode the end of the file (10). The procedure
      *> of the mode is executed each time. EXTEND and the series of
      *> file-names are shown by 1985-SR-X_5_5_3-1-use-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USEMODES.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RF1 ASSIGN TO "USEMODES.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD  RF1.
       01  RR PIC X(3).
       WORKING-STORAGE SECTION.
       01  RK PIC 9(3).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-IN SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON INPUT.
       D-IN-P.
           DISPLAY "USE INPUT".
       D-OUT SECTION.
           USE GLOBAL AFTER ERROR PROCEDURE OUTPUT.
       D-OUT-P.
           DISPLAY "USE OUTPUT".
       D-IO SECTION.
           USE AFTER EXCEPTION PROCEDURE ON I-O.
       D-IO-P.
           DISPLAY "USE I-O".
       END DECLARATIVES.
       M SECTION.
       M-P.
           OPEN OUTPUT RF1.
           MOVE "ONE" TO RR.
           MOVE 1 TO RK.
           WRITE RR.
           DISPLAY "WRITTEN".
           MOVE "ONE" TO RR.
           WRITE RR.
           CLOSE RF1.
           OPEN I-O RF1.
           MOVE 7 TO RK.
           READ RF1.
           CLOSE RF1.
           OPEN INPUT RF1.
           READ RF1 NEXT RECORD.
           DISPLAY RR.
           READ RF1 NEXT RECORD.
           CLOSE RF1.
           STOP RUN.
