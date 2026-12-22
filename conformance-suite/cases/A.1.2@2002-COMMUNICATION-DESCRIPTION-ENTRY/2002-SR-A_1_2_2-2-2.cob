      *>--- conformance-case
      *> id: 2002-SR-A_1_2_2-2-2
      *> rules: [2002-SR-A.1.2.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.2.2 SR2 (Communication description entry). A refusal:
      *> the rule forbids line 9 of the program below, and WiseOwl
      *> refuses it at 2002 with COBOL6169 there; a compiler that
      *> accepts it fails. Placed from written and run by inventory-2002
      *> w3 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDU.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X.
       COMMUNICATION SECTION.
       CD CDIN FOR INITIAL INPUT
           SYMBOLIC QUEUE IS Q.
       PROCEDURE DIVISION USING P.
           STOP RUN.
