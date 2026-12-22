      *>--- conformance-case
      *> id: 2002-SR-14_7_2_2-L2_1-2
      *> rules: [2002-SR-14.7.2.2-L2.1, 2014-SR-14.8.2.2-p2,
      *>    2014-SR-14.8.2.2-L2.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.2.2 SRL2.1 (Returning items). A refusal: the rule
      *> forbids line 13 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0828 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE CC.
       01 RES PIC $$$9.99.
       PROCEDURE DIVISION.
           INVOKE CC "NEW" RETURNING O
           INVOKE O "GETV" RETURNING RES
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       CLASS-ID. CC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "$".
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LV PIC $$$9.99.
       PROCEDURE DIVISION RETURNING LV.
           MOVE 12.5 TO LV
           GOBACK.
       END METHOD GETV.
       END OBJECT.
       END CLASS CC.
