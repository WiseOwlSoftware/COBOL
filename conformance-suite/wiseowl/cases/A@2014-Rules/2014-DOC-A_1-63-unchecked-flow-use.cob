      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-flow-use
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-FLOW-USE  the OPEN of F2 in the active USE procedure would
      *>     execute that procedure again: it is not entered, the status
      *>     35 is stored, and the procedure goes on.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A163D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "d14a163d1.dat" FILE STATUS IS S1.
           SELECT F2 ASSIGN TO "d14a163d2.dat" FILE STATUS IS S2.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(4).
       FD F2.
       01 R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01 S1 PIC XX.
       01 S2 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON INPUT.
       D-P.
           DISPLAY "USE " S1 " " S2
           OPEN INPUT F2
           DISPLAY "USE GOES ON " S2.
       END DECLARATIVES.
       M SECTION.
       M-P.
           OPEN INPUT F1
           DISPLAY "AFTER " S1 " " S2
           STOP RUN.
