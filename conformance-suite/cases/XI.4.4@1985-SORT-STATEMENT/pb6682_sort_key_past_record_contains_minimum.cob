      *>--- conformance-case
      *> id: pb6682_sort_key_past_record_contains_minimum
      *> rules: [1985-SR-XI.4.4.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: pb6682_sort_key_past_record_contains_minimum-control
      *> source-format: fixed
      *>---
      *> §1985:XI.4.4.3 SR4 f). The records of the sort file have a
      *> variable length, and the smallest size its RECORD clause states
      *> is 6 characters. The key of the marked SORT statement, SK, is
      *> characters 7 to 10 of the record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6682SK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB6682SK.TMP".
           SELECT U1 ASSIGN TO "PB6682SK1.DAT".
           SELECT G1 ASSIGN TO "PB6682SK2.DAT".
       DATA DIVISION.
       FILE SECTION.
       SD SW RECORD CONTAINS 6 TO 14 CHARACTERS.
       01 SR.
          05 SN PIC 9(5).
          05 ST PIC X OCCURS 1 TO 9 TIMES DEPENDING ON SN.
       01 SR2.
          05 SA PIC X(6).
          05 SK PIC X(4).
       FD U1.
       01 U1R PIC X(10).
       FD G1 RECORD IS VARYING IN SIZE FROM 5 TO 15 CHARACTERS.
       01 G1R PIC X(15).
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT U1.
           MOVE "00005ABCDE" TO U1R.
           WRITE U1R.
           CLOSE U1.
<<         SORT SW ASCENDING KEY SK
               USING U1 GIVING G1.
           DISPLAY "DONE".
           STOP RUN.
