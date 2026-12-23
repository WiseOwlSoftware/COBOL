      *>--- conformance-case
      *> id: 2014-SR-14_9_22_2-5-2
      *> rules: [2014-SR-14.9.22.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.22.2 SR5 (INVOKE statement). A refusal: the rule
      *> forbids line 43 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0828 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. DF INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. FARG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LN PIC 9(4).
       PROCEDURE DIVISION USING LN.
           DISPLAY "FARG"
           GOBACK.
       END METHOD FARG.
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
       END OBJECT.
       END CLASS DF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS DF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 1.
       01 X PIC X(9) VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE DF "FARG" USING X
           STOP RUN.
       END PROGRAM DPROG.
