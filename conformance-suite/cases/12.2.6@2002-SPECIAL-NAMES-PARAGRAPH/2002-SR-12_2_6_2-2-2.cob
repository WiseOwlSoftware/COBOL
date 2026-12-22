      *>--- conformance-case
      *> id: 2002-SR-12_2_6_2-2-2
      *> rules: [2002-SR-12.2.6.2-2, 2014-SR-12.3.6.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.6.2 SR2 (SPECIAL-NAMES paragraph). A refusal: the
      *> rule forbids line 12 of the program below, and WiseOwl refuses
      *> it at 2002 with COBOL2644 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. CRTCLS INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS HEXD IS "0" THRU "9".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CRTST PIC X(4).
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOWIT.
       PROCEDURE DIVISION.
           DISPLAY "SHOWIT"
           EXIT METHOD.
       END METHOD SHOWIT.
       END OBJECT.
       END CLASS CRTCLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CRTCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE CRTCLS.
       PROCEDURE DIVISION.
           INVOKE CRTCLS "NEW" RETURNING OBJ
           INVOKE OBJ "SHOWIT"
           STOP RUN.
       END PROGRAM MAINPROG.
