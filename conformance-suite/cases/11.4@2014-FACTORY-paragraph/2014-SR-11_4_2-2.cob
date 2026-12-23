      *>--- conformance-case
      *> id: 2014-SR-11_4_2-2
      *> rules: [2014-SR-11.4.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:11.4.2 SR2 (FACTORY paragraph). A refusal: the rule
      *> forbids line 22 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0841 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. G42I.
       PROCEDURE DIVISION.
       METHOD-ID. PI.
       PROCEDURE DIVISION.
       END METHOD PI.
       END INTERFACE G42I.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. G42J.
       PROCEDURE DIVISION.
       METHOD-ID. PJ.
       PROCEDURE DIVISION.
       END METHOD PJ.
       END INTERFACE G42J.
       IDENTIFICATION DIVISION.
       CLASS-ID. G42C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE G42I
           INTERFACE G42J.
       FACTORY. IMPLEMENTS G42I G42J.
       PROCEDURE DIVISION.
       METHOD-ID. PI.
       PROCEDURE DIVISION.
           DISPLAY "PI".
       END METHOD PI.
       END FACTORY.
       END CLASS G42C.
