      *>--- conformance-case
      *> id: 2014-SR-14_9_22_2-21-2
      *> rules: [2014-SR-14.9.22.2-21]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.22.2 SR21 (INVOKE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> portable: unverified
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVSND2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CSN2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT RECORD.
          05 KN PIC 9(4) VALUE 21.
          05 KB PIC 1(4) VALUE B"1100".
       PROCEDURE DIVISION.
       MAIN.
           INVOKE CSN2 "TV" USING BY VALUE KN + 1.
           INVOKE CSN2 "TV" USING KN.
           INVOKE CSN2 "TN" USING KN + 2.
           INVOKE CSN2 "TB" USING KB B-OR B"0010".
           INVOKE CSN2 "TB" USING BY CONTENT KB.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM INVSND2.
       IDENTIFICATION DIVISION.
       CLASS-ID. CSN2 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. TN.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 E PIC ZZZ9.
       LINKAGE SECTION.
       01 L PIC 9(4).
       PROCEDURE DIVISION USING L.
           MOVE L TO E.
           DISPLAY "TN=" E.
       END METHOD TN.
       METHOD-ID. TV.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 E PIC ZZZ9.
       LINKAGE SECTION.
       01 L PIC 9(4).
       PROCEDURE DIVISION USING BY VALUE L.
           MOVE L TO E.
           DISPLAY "TV=" E.
       END METHOD TV.
       METHOD-ID. TB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(4).
       PROCEDURE DIVISION USING L.
           DISPLAY "TB=" L.
       END METHOD TB.
       END FACTORY.
       END CLASS CSN2.
