      *>--- conformance-case
      *> id: pb6770_sort_key_past_smallest_record_under_record_contains
      *> rules: [1985-SR-XI.4.4.3-4]
      *> source-format: fixed
      *>---
      *> kb/Work PB6770, the SORT arm of
      *> pb6770_prime_key_past_smallest_record_under_record_contains.
      *> §1985:XI.4.4.3 SR4f (cite.py OK): "where x equals the minimum
      *> record size specified for the file referenced by file-name-1".
      *> §1985:VII.3.8.4 GR14 (cite.py OK): "the size of each data record is
      *> completely defined in the record description entry", so the minimum
      *> is the smaller of integer-4 (30) and the smallest record described
      *> (SR, 10): 10, and SK at positions 21 to 25 of SR2 is past it.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6770SK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB6770SK.TMP".
           SELECT U1 ASSIGN TO "PB6770SK1.DAT".
           SELECT G1 ASSIGN TO "PB6770SK2.DAT".
       DATA DIVISION.
       FILE SECTION.
       SD SW RECORD CONTAINS 30 TO 50 CHARACTERS.
       01 SR PIC X(10).
       01 SR2.
          05 FILLER PIC X(20).
          05 SK PIC X(5).
          05 FILLER PIC X(25).
       FD U1 RECORD IS VARYING IN SIZE FROM 10 TO 50 CHARACTERS.
       01 U1R PIC X(50).
       FD G1 RECORD IS VARYING IN SIZE FROM 10 TO 50 CHARACTERS.
       01 G1R PIC X(50).
       PROCEDURE DIVISION.
       P0.
           SORT SW ASCENDING KEY SK
               USING U1 GIVING G1.
           STOP RUN.
