      *>--- conformance-case
      *> id: 2014-SR-8_8_4_1_7_2-1
      *> rules: [2014-SR-8.8.4.1.7.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.8.4.1.7.2 SR1 (Omitted-argument condition). A refusal:
      *> the rule forbids line 32 of the program below, and WiseOwl
      *> refuses it at 2014 with COBOL1686 there; a compiler that
      *> accepts it fails. Placed from written and run by inventory-2014
      *> r7 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D32M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS D32K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE D32K.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE D32K "NEW" RETURNING O
           INVOKE O "TAKE" USING OMITTED
           GOBACK.
       END PROGRAM D32M.

       IDENTIFICATION DIVISION.
       CLASS-ID. D32K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC X(4).
       01  Q PIC X(4).
       PROCEDURE DIVISION USING OPTIONAL P.
       MAIN-PARA.
           IF Q IS OMITTED
               DISPLAY "OMITTED"
           END-IF.
       END METHOD TAKE.
       END OBJECT.
       END CLASS D32K.
