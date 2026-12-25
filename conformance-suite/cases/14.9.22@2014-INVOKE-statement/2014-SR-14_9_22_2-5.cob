      *>--- conformance-case
      *> id: 2014-SR-14_9_22_2-5
      *> rules: [2014-SR-14.9.22.2-5, 2002-SR-14.8.22.2-5,
      *>    SR-14.9.23.3-5]
      *> requires: [A.3-15]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-14_9_22_2-5-control
      *>---
      *> §2014:14.9.22.2 SR5 (INVOKE statement). A refusal: the rule
      *> forbids line 59 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0828 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. DK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. FMETH.
       PROCEDURE DIVISION.
           DISPLAY "FMETH"
           GOBACK.
       END METHOD FMETH.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. IMETH.
       PROCEDURE DIVISION.
           DISPLAY "IMETH"
           GOBACK.
       END METHOD IMETH.
       IDENTIFICATION DIVISION.
       METHOD-ID. BYREF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LN PIC 9(4).
       PROCEDURE DIVISION USING LN.
           DISPLAY "BYREF " "OK"
           GOBACK.
       END METHOD BYREF.
       IDENTIFICATION DIVISION.
       METHOD-ID. BYVAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LN PIC S9(4) BINARY.
       PROCEDURE DIVISION USING BY VALUE LN.
           DISPLAY "BYVAL"
           GOBACK.
       END METHOD BYVAL.
       END OBJECT.
       END CLASS DK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS DK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE DK.
       01 N PIC S9(4) BINARY VALUE 42.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE DK "NEW" RETURNING O
<<         INVOKE O "BYVAL" USING BY CONTENT N
           STOP RUN.
       END PROGRAM DPROG.
