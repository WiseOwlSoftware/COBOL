      *>--- conformance-case
      *> id: 2002-SR-14_8_22_2-7
      *> rules: [2002-SR-14.8.22.2-7, 2014-SR-14.9.22.2-7,
      *>    SR-14.9.23.3-7]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-14_8_22_2-7-control
      *>---
      *> §2002:14.8.22.2 SR7 (INVOKE statement). A refusal: the rule
      *> forbids line 13 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0866 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE BASE.
       01 UOBJ USAGE OBJECT REFERENCE.
       01 MNAME PIC X(30) VALUE "FactoryObject".
       PROCEDURE DIVISION.
<<         INVOKE OBJ MNAME
           STOP RUN.
