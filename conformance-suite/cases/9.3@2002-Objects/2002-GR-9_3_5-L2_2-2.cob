      *>--- conformance-case
      *> id: 2002-GR-9_3_5-L2_2-2
      *> rules: [2002-GR-9.3.5-L2.2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.3.5 GRL2.2 (Objects). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2002 w1 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. KA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION.
           DISPLAY "KA-M".
       END METHOD M.
       END OBJECT.
       END CLASS KA.
       IDENTIFICATION DIVISION.
       CLASS-ID. KB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION.
           DISPLAY "KB-M".
       END METHOD M.
       END OBJECT.
       END CLASS KB.
       IDENTIFICATION DIVISION.
       CLASS-ID. KC INHERITS FROM KA KB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS KA
           CLASS KB.
       END CLASS KC.
       IDENTIFICATION DIVISION.
       CLASS-ID. KD INHERITS FROM KB KA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS KA
           CLASS KB.
       END CLASS KD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS KC
           CLASS KD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OC USAGE OBJECT REFERENCE KC.
       01 OD USAGE OBJECT REFERENCE KD.
       PROCEDURE DIVISION.
           INVOKE KC "NEW" RETURNING OC
           INVOKE KD "NEW" RETURNING OD
           INVOKE OC "M"
           INVOKE OD "M"
           STOP RUN.
       END PROGRAM MAINPROG.
