      *>--- conformance-case
      *> id: fd-line-sequential-with-record-contains-range
      *> rules: [SR-13.4.5.3-4]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: fd-line-sequential-with-record-contains-range-control
      *> source-format: fixed
      *>---
      *> §2023:13.4.5.3 SR4, for the LINE SEQUENTIAL phrase of the
      *> ORGANIZATION clause: "neither the BLOCK CONTAINS clause nor
      *> the RECORD CONTAINS clause shall be specified." The clause
      *> here is written RECORD CONTAINS integer-4 TO integer-5.
      *> Fails if only RECORD CONTAINS with one integer is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M420LSR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m420lsr.txt"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
<<     FD  F RECORD CONTAINS 1 TO 10 CHARACTERS.
       01  F-ONE PIC X.
       01  F-TEN PIC X(10).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "CONTROL".
           STOP RUN.
