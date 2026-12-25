      *>--- conformance-case
      *> id: GR-14_9_39_4-10
      *> rules: [GR-14.9.39.4-10, GR-14.9.39.1-p1, FMT-14.9.39.2,
      *>    SR-14.9.39.3-13]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.4 GR10 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> F-REF2 has no class-name in its description, so it needs no
      *> FACTORY phrase (§2023:14.9.39.3 SR13).
       IDENTIFICATION DIVISION.
       CLASS-ID. GREETER.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GREETER.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET AS "GREET".
       PROCEDURE DIVISION.
           DISPLAY "FACTORY GREET".
       END METHOD GREET.
       END FACTORY.
       END CLASS GREETER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GREETER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F-REF1 USAGE OBJECT REFERENCE FACTORY OF GREETER.
       01 F-REF2 USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           IF F-REF1 = NULL
               DISPLAY "NULL BEFORE"
           END-IF
           SET F-REF1 F-REF2 TO GREETER
           IF F-REF1 NOT = NULL
               DISPLAY "REF1 SET"
           END-IF
           IF F-REF2 NOT = NULL
               DISPLAY "REF2 SET"
           END-IF
           IF F-REF1 = F-REF2
               DISPLAY "SAME FACTORY"
           END-IF
           INVOKE F-REF1 "GREET"
           STOP RUN.
       END PROGRAM MAINPROG.
