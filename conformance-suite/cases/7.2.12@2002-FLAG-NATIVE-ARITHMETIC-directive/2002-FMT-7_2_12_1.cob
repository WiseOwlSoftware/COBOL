      *>--- conformance-case
      *> id: 2002-FMT-7_2_12_1
      *> rules: [2002-FMT-7.2.12.1, 2014-FMT-7.3.13.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.12.1 (FLAG-NATIVE-ARITHMETIC directive). A refusal:
      *> the rule forbids line 1 of the program below, and WiseOwl
      *> refuses it at 2002 with COBOL1622 there; a compiler that
      *> accepts it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>FLAG-NATIVE-ARITHMETIC YES
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNATARIT.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
