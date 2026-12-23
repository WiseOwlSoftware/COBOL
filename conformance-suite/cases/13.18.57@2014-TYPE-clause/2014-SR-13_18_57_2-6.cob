      *>--- conformance-case
      *> id: 2014-SR-13_18_57_2-6
      *> rules: [2014-SR-13.18.57.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.57.2 SR6 (TYPE clause). A refusal: the rule forbids
      *> line 8 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL1532 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r14 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DSR6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S TYPEDEF STRONG.
           05  F PIC X(2).
       01  W TYPEDEF.
           05  A TYPE S.
       01  V TYPE W.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "OK" TO F OF A OF V.
           DISPLAY F OF A OF V.
           STOP RUN.
