      *>--- conformance-case
      *> id: pb6827_sort_release_odo_record_key_past_minimum
      *> rules: [1985-SR-XI.4.4.3-4]
      *> accept: [85]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE. The key lies in storage of the table elements above
      *> N, whose content is undefined (§1985:VI.5.8.4 GR2b), and the text
      *> does not say that a record of 12 characters carries them. WiseOwl
      *> sends such a record no shorter than the minimum record size, with
      *> the content of the record area (docs/conformance/3/
      *> D-85-FORMAT3-KEY-MINIMUM.md), so a key that its rule admits is
      *> always in the record.
      *> kb/Work PB6827. SD SW RECORD CONTAINS 57 TO 60 over SR1 (X(5), N, a
      *> table OCCURS 1 TO 10 DEPENDING ON N) and SR2 (60, the key SK at
      *> positions 20 to 24). §1985:VII.3.8.4 GR15 sizes SR1 at 57 (kb/Work
      *> PB5731), so x of §1985:XI.4.4.3 SR4f is 57 and SK is legal. The input
      *> procedure RELEASEs SR1 at N = 1 (12 characters) with SK set in the
      *> record area; the RELEASE sends it no shorter than 57, so the record
      *> carries the SK it is to be sorted on. All cite.py --check OK.
      *> DERIVATION: released KEY03, KEY01, KEY02; sorted ascending on SK:
      *> KEY01 (AAAAA 01 XXXXX), KEY02 (BBBBB 01 YYYYY), KEY03 (CCCCC 01
      *> ZZZZZ), each 57 characters in G1, positions 13 to 19 spaces.
      *> Fails if: the program is refused with COBOL0874, or the records come
      *> out in release order (sorted on spaces) or without their keys.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6827SR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB6827SR.TMP".
           SELECT G1 ASSIGN TO "PB6827SR.DAT".
       DATA DIVISION.
       FILE SECTION.
       SD  SW RECORD CONTAINS 57 TO 60 CHARACTERS.
       01  SR1.
           05  XX PIC X(5).
           05  N PIC 99.
           05  T PIC X(5) OCCURS 1 TO 10 DEPENDING ON N.
       01  SR2.
           05  FILLER PIC X(19).
           05  SK PIC X(5).
           05  FILLER PIC X(36).
       FD  G1 RECORD CONTAINS 57 TO 60 CHARACTERS.
       01  G1R PIC X(60).
       01  G1S PIC X(57).
       WORKING-STORAGE SECTION.
       01  EOF-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SW ASCENDING KEY SK
               INPUT PROCEDURE IS IP GIVING G1.
           OPEN INPUT G1.
           PERFORM UNTIL EOF-SW = "Y"
               READ G1 AT END MOVE "Y" TO EOF-SW
                   NOT AT END DISPLAY "[" G1S (1:24) "]"
               END-READ
           END-PERFORM.
           CLOSE G1.
           STOP RUN.
       IP.
           MOVE SPACES TO SR2.
           MOVE "KEY03" TO SK.
           MOVE "CCCCC" TO XX.
           MOVE 1 TO N.
           MOVE "ZZZZZ" TO T (1).
           RELEASE SR1.
           MOVE SPACES TO SR2.
           MOVE "KEY01" TO SK.
           MOVE "AAAAA" TO XX.
           MOVE 1 TO N.
           MOVE "XXXXX" TO T (1).
           RELEASE SR1.
           MOVE SPACES TO SR2.
           MOVE "KEY02" TO SK.
           MOVE "BBBBB" TO XX.
           MOVE 1 TO N.
           MOVE "YYYYY" TO T (1).
           RELEASE SR1.
