      *>--- conformance-case
      *> id: 2014-GR-9_3_8_1_2-7
      *> rules: [2014-GR-9.3.8.1.2-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:9.3.8.1.2 GR7 (Conformance for object orientation). A
      *> refusal: the rule forbids line 22 of the program below, and
      *> WiseOwl refuses it at 2014 with COBOL0841 there; a compiler
      *> that accepts it fails. Placed from written and run by
      *> inventory-2014 r8 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. SI.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P.
          05 F PIC X(4).
       PROCEDURE DIVISION USING P.
       END METHOD M.
       END INTERFACE SI.
       IDENTIFICATION DIVISION.
       CLASS-ID. SC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE SI.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS SI.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 TT TYPEDEF STRONG.
          05 F PIC X(4).
       01 P TYPE TT.
       PROCEDURE DIVISION USING P.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS SC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S16ST.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM S16ST.
