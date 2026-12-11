      *>--- conformance-case
      *> id: pb6682_sort_key_past_record_contains_minimum
      *> rules: [1985-SR-XI.4.4.3-4]
      *> source-format: fixed
      *>---
      *> kb/Work PB6682, the SORT arm of pb6682_prime_key_past_record_contains_minimum. §1985:XI.4.4.3 SR4f (cite.py OK):
      *> "where x equals the minimum record size specified for the file referenced by file-name-1".
      *> §1985:VII.3.8.4 GR14 (cite.py OK) makes the minimum of a format 3 RECORD clause its integer-4, here 6, so the key
      *> SK at positions 7 to 10 of SR2 is past it (SR holds 6 characters when its table has one occurrence and no SK).
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6682SK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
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
           SORT SW ASCENDING KEY SK
               USING U1 GIVING G1.
           STOP RUN.
