      *>--- conformance-case
      *> id: pb5215_group_condition_name_alphanumeric
      *> rules: [SR-13.18.63.3-4, GR-8.3.2.2.4-p1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> kb/Work PB5215 - the legal side. An alphanumeric group item has class
      *> and category alphanumeric (§2023:8.5.2.1), and a condition-name takes its conditional
      *> variable's characteristics (§2023:13.18.63.4 GR19; §1985:VI.5.15.5 GR1),
      *> so §2023:13.18.63.3 SR4 sentence 1 ("literals in the VALUE clause shall
      *> be alphanumeric literals", cite.py --check OK) admits the nonnumeric
      *> literals below on the group G of four characters, a THRU range among
      *> them. DERIVATION: after SET G-AB TO TRUE the group holds "AB  "
      *> (aligned left, space filled), so G-AB is true, G-RNG (VALUE "AA"
      *> THRU "AZ", alphanumeric compare of "AB  " against each end after
      *> space extension) is true and G-CD is false.
      *> Fails if: a nonnumeric literal on a group's condition-name is refused.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5215OK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           88 G-AB VALUE "AB".
           88 G-CD VALUE "CD".
           88 G-RNG VALUE "AA" THRU "AZ".
           05 A1 PIC X(2).
           05 A2 PIC X(2).
       PROCEDURE DIVISION.
       P1.
           SET G-AB TO TRUE.
           IF G-AB DISPLAY "G-AB TRUE" ELSE DISPLAY "G-AB FALSE".
           IF G-CD DISPLAY "G-CD TRUE" ELSE DISPLAY "G-CD FALSE".
           IF G-RNG DISPLAY "G-RNG TRUE" ELSE DISPLAY "G-RNG FALSE".
           DISPLAY "G [" G "]".
           STOP RUN.
