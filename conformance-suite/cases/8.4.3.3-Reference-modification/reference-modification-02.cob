      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb201-refmod-group-bound
      *> rules: [SR-8.4.3.3.3-4]
      *> portable: unverified
      *>---
      *> The SIBLING position (kb/Work PB201, and the two-arm law): 8.4.3.3.3
      *> rule 4 - "Leftmost-position and length shall be arithmetic expressions" -
      *> carries 8.8.1.1 to a reference-modification bound exactly as 8.4.2.3.2
      *> carries it to a subscript, so an alphanumeric GROUP (8.5.2.1: "an
      *> alphanumeric group item has class and category alphanumeric") is
      *> inadmissible here for the same reason and at every edition.
      *> Measured on e4850fc7 under --permissive: CS1503 '_T_0' to 'long'.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB201N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WG.
          05 WF1 PIC 9(2) VALUE 2.
       01 W  PIC X(5) VALUE "ABCDE".
       01 R2 PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           MOVE W(WG:2) TO R2
           STOP RUN.
      *>--- test
      *> id: pb1457_search_all_sending_refmod_legal
      *> rules: [SR-8.4.3.3.3-5]
      *> accept: [85]
      *>---
      *> kb/Work PB1457 - POSITIVE CONTROL for the data-name-n reference-modifier screen on SEARCH ALL Format 2
      *> (ISO 14.9.37.3 SR8 + 8.4.3.3.3 NOTE). The screen is for data-name-1 / data-name-2 ONLY: the KEY side is
      *> subscripted by the first index-name and carries NO reference modifier, while the sending side is
      *> identifier-3 (14.9.37.2), an identifier, which 8.4.3.3.3 SR1 allows to be reference-modified. Both
      *> conjuncts here compare an unmodified key operand against a reference-modified sender, so the program
      *> must compile and find the second occurrence (K1 = "AA", K2 = "20").
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1457P1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W   PIC X(8) VALUE "AA20QQQQ".
       01 N   PIC 99.
       01 TB.
          05 T OCCURS 3 TIMES ASCENDING KEY IS K1 K2 INDEXED BY IX.
             10 K1 PIC X(2).
             10 K2 PIC X(2).
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "AA" TO K1 (1).
           MOVE "10" TO K2 (1).
           MOVE "AA" TO K1 (2).
           MOVE "20" TO K2 (2).
           MOVE "BB" TO K1 (3).
           MOVE "10" TO K2 (3).
           SEARCH ALL T
               AT END DISPLAY "NONE"
               WHEN K1 (IX) = W (1:2)
                AND K2 (IX) = W (3:2)
                   SET N TO IX
                   MOVE N TO N-E
                   DISPLAY "FOUND=" N-E
           END-SEARCH.
           EXIT PROGRAM.
       END PROGRAM PB1457P1.
