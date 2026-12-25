      *>--- conformance-case
      *> id: pb1139-sort-in-sort-procedure
      *> rules: [SR-14.9.40.3-3]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: pb1139-sort-in-sort-procedure-control
      *> source-format: fixed
      *>---
      *> kb/Work PB1139 - A FILE SORT IN THE INPUT PROCEDURE OF ANOTHER FILE SORT IS REFUSED.
      *>   cite.py --check 14.9.40.3 "A SORT statement shall not appear in imperative-statement-1 of an
      *>     exception-checking PERFORM statement, in an input or output procedure, or in a declarative procedure."
      *>     -> OK §2023:14.9.40.3 SR3
      *> No check asked the procedure ranges about a SORT (only MERGE and COMMIT/ROLLBACK, and only from 2023), so the
      *> statement compiled clean. SR3 is a COBOL-2023 rule: 2002 and 2014 let a SORT "appear anywhere in the procedure
      *> division except" the declarative portion, and 1985 forbids only executing one there (kb/Work PB5274).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1139C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB1139C.tmp".
           SELECT SW2 ASSIGN TO "PB1139Cs2.tmp".
           SELECT F1 ASSIGN TO "PB1139C1.dat".
           SELECT F2 ASSIGN TO "PB1139C2.dat".
           SELECT F3 ASSIGN TO "PB1139C3.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 SK PIC 9(4).
       SD SW2.
       01 SR2.
          05 SK2 PIC 9(4).
       FD F1.
       01 R1 PIC X(4).
       FD F2.
       01 R2 PIC X(4).
       FD F3.
       01 R3 PIC X(4).
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F1
           MOVE "1234" TO R1
           WRITE R1
           CLOSE F1
           SORT SW ASCENDING KEY SK
               INPUT PROCEDURE IS LOADIT
               GIVING F3
           DISPLAY "DONE"
           STOP RUN.
       LOADIT SECTION.
       L1.
<<         SORT SW2 ASCENDING KEY SK2 USING F1 GIVING F2.
