      *>--- conformance-case
      *> id: GR-8_5_3_1-p3
      *> rules: [GR-8.5.3.1-p3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.5.3.1 (Types). A refusal: the rule forbids line 17 of
      *> the program below, and WiseOwl refuses it at 2023 with
      *> COBOL1533 there; a compiler that accepts it fails. Placed from
      *> written and run by inventory-2023 new-04 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:8.5.3.1: a group subordinate to an item typed by a
      *> STRONG type declaration is strongly typed, so a MOVE from an
      *> alphanumeric item to it is refused (§2023:14.9.25.3 SR2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D531P3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OUT-T TYPEDEF STRONG.
          05 SUBG.
             10 SX PIC X(2).
       01 S TYPE OUT-T.
       01 PLAIN PIC X(2) VALUE "AB".
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE PLAIN TO SX OF S
      *> the next statement is refused
           MOVE PLAIN TO SUBG OF S
           STOP RUN.
