      *>--- conformance-case
      *> id: 2014-SR-14_9_22_2-6
      *> rules: [2014-SR-14.9.22.2-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.22.2 SR6 (INVOKE statement). A refusal: the rule
      *> forbids line 61 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0866 there; a compiler that accepts it fails.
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
           DISPLAY "BYREF"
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
       01 U USAGE OBJECT REFERENCE.
       01 N PIC 9(4) VALUE 42.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE DK "NEW" RETURNING O
           SET U TO O
           INVOKE U "BYREF" USING BY VALUE N
           STOP RUN.
       END PROGRAM DPROG.
