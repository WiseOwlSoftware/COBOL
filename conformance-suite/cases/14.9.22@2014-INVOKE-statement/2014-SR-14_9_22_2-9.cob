      *>--- conformance-case
      *> id: 2014-SR-14_9_22_2-9
      *> rules: [2014-SR-14.9.22.2-9]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.22.2 SR9 (INVOKE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. DK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. BYREF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LN PIC X(4).
       PROCEDURE DIVISION USING LN.
           MOVE "ZZZZ" TO LN
           GOBACK.
       END METHOD BYREF.
       END OBJECT.
       END CLASS DK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS DK.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "drf9.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FR PIC X(4).
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE DK.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE DK "NEW" RETURNING O
           OPEN OUTPUT F
           MOVE "AAAA" TO FR
           INVOKE O "BYREF" USING FR
           DISPLAY "FILE [" FR "]"
           CLOSE F
           STOP RUN.
       END PROGRAM DPROG.
