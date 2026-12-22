      *>--- conformance-case
      *> id: 2014-SR-13_18_57_2-4
      *> rules: [2014-SR-13.18.57.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.57.2 SR4 (TYPE clause). A refusal: the rule forbids
      *> line 13 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL5991 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r14 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> draft for 2014-SR-13.18.57.2-4: refusal: a shorter record implicitly redefines part of a strongly-typed record
      *> portable: unverified
      *> source-format: fixed
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "f.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 BIG TYPE T1.
       01 SMALL PIC X(4).
       WORKING-STORAGE SECTION.
       01 T1 IS TYPEDEF STRONG.
          05 A PIC X(4).
          05 B PIC X(4).
       PROCEDURE DIVISION.
           STOP RUN.
