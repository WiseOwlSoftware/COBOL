      *>--- conformance-case
      *> id: 2002-SR-14_8_22_2-6
      *> rules: [2002-SR-14.8.22.2-6, 2014-SR-14.9.22.2-6,
      *>    SR-14.9.23.3-6]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-14_8_22_2-6-control
      *>---
      *> §2002:14.8.22.2 SR6 (INVOKE statement). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0866 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVK6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OBJ USAGE OBJECT REFERENCE.
       01  X   PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
<<         INVOKE OBJ "M" USING BY CONTENT X
           STOP RUN.
