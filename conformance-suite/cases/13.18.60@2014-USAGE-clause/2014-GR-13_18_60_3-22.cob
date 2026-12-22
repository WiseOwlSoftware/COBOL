      *>--- conformance-case
      *> id: 2014-GR-13_18_60_3-22
      *> rules: [2014-GR-13.18.60.3-22]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.60.3 GR22 (USAGE clause). A refusal: the rule
      *> forbids line 12 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0869 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r14 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRADDR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TT TYPEDEF STRONG.
          05 F1 PIC X(4).
       01 PT TYPEDEF USAGE POINTER TO TT.
       01 P TYPE PT.
       01 C PIC X(8) VALUE "12345678".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET P TO ADDRESS OF C
           STOP RUN.
