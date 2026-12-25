      *>--- conformance-case
      *> id: 1985-GR-VII_3_8_4-15
      *> rules: [1985-GR-VII.3.8.4-15]
      *> flag: {kind: syntax, at: [85], why: "a record description
      *>     larger than integer-1 breaks a syntax rule of the clause
      *>     (§1985:VII.3.8.3 SR1)", conflict: "the RECORD clause, whose
      *>     integer-1 is 10, and the record description entry R1"}
      *> control: 1985-GR-VII_3_8_4-15-control
      *> source-format: fixed
      *>---
      *> §1985:VII.3.8.4 GR15: "The size of a record is determined by
      *> the sum of the number of characters in all fixed length
      *> elementary items plus the sum of the maximum number of
      *> characters in any variable length item subordinate to the
      *> record." R1 has one position and a table of one to ten: 11.
      *> Integer-1 is 10, and §1985:VII.3.8.3 SR1 forbids a larger
      *> record. Fails if the table counts with its minimum (2) or with
      *> the occurrences in use.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C7SIZE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "C7F1.DAT"
               FILE STATUS IS ST1.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
<<         RECORD CONTAINS 10 CHARACTERS.
<<     01  R1.
           05  R1-N PIC 9.
           05  R1-T PIC X OCCURS 1 TO 10 TIMES DEPENDING ON R1-N.
       WORKING-STORAGE SECTION.
       01  ST1 PIC XX VALUE "XX".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1.
           MOVE 2 TO R1-N.
           MOVE "A" TO R1-T (1).
           MOVE "B" TO R1-T (2).
           WRITE R1.
           DISPLAY "WRITE " ST1.
           CLOSE F1.
           STOP RUN.
