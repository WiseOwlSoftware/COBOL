      *>--- conformance-case
      *> id: 2002-SR-14_8_21_2-3
      *> rules: [2002-SR-14.8.21.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.21.2 SR3 (INSPECT statement). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1757 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(5) VALUE "A5B55".
       01 WS-C PIC 9(2) VALUE 0.
       PROCEDURE DIVISION.
           INSPECT WS-X TALLYING WS-C FOR ALL 5.
           DISPLAY WS-C.
           STOP RUN.
