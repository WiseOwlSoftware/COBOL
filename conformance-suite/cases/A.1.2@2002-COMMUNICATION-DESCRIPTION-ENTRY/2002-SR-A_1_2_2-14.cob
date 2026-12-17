      *>--- conformance-case
      *> id: 2002-SR-A_1_2_2-14
      *> rules: [2002-SR-A.1.2.2-14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.2.2 SR14 (Communication description entry). A
      *> refusal: the rule forbids line 6 of the program below, and
      *> WiseOwl refuses it at 2002 with COBOL6169 there; a compiler
      *> that accepts it fails. Placed from the audit's draft, confirmed
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CDTEST.
000300 DATA DIVISION.
000400 COMMUNICATION SECTION.
000500 CD CDIO FOR I-O.
000600 01 CDIO-REC PIC X(34).
000700 PROCEDURE DIVISION.
000800     STOP RUN.
