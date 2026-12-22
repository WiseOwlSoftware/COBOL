      *>--- conformance-case
      *> id: 2002-SR-7_1_2_2-16-2
      *> rules: [2002-SR-7.1.2.2-16, 2014-SR-7.2.2.2-15]
      *> files: [LIBPW.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.1.2.2 SR16 (COPY statement). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2572 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYPWL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PFX-A PIC X(3) VALUE "OLD".
       01 NEW-A PIC X(3) VALUE "NEW".
       PROCEDURE DIVISION.
           COPY LIBPW REPLACING LEADING =="PFX-"== BY ==NEW-==.
           STOP RUN.
