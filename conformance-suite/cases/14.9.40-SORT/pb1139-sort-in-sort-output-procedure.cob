      *>--- conformance-case
      *> id: pb1139-sort-in-sort-output-procedure
      *> rules: [SR-14.9.40.3-3]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: pb1139-sort-in-sort-output-procedure-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.3 SR3. The marked SORT statement stands in the
      *> output procedure of another SORT statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1139D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB1139D.tmp".
           SELECT SW2 ASSIGN TO "PB1139Ds2.tmp".
           SELECT F1 ASSIGN TO "PB1139D1.dat".
           SELECT F2 ASSIGN TO "PB1139D2.dat".
           SELECT F3 ASSIGN TO "PB1139D3.dat".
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
               USING F1
               OUTPUT PROCEDURE IS UNLOADIT
           DISPLAY "DONE"
           STOP RUN.
       UNLOADIT SECTION.
       L1.
           RETURN SW AT END CONTINUE END-RETURN.
<<         SORT SW2 ASCENDING KEY SK2 USING F1 GIVING F2.
