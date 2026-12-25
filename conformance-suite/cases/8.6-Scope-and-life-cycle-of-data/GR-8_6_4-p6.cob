      *>--- conformance-case
      *> id: GR-8_6_4-p6
      *> rules: [GR-8.6.4-p6, GR-8.6.4-p8, GR-8.6.4-p9,
      *>    2014-GR-8.6.3-p8, 2002-GR-8.6.3-p8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.6.4 (Scope and life cycle of data). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2023 new-04 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:8.6.4: there is one copy of each static item that a
      *> factory or object inherits, in each class and instance.
       IDENTIFICATION DIVISION.
       CLASS-ID. SUPC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FC PIC X VALUE "A".
       PROCEDURE DIVISION.
       METHOD-ID. FSTEP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X.
       PROCEDURE DIVISION RETURNING R.
           MOVE FC TO R
           MOVE "B" TO FC.
       END METHOD FSTEP.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OC PIC X VALUE "A".
       PROCEDURE DIVISION.
       METHOD-ID. OSTEP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X.
       PROCEDURE DIVISION RETURNING R.
           MOVE OC TO R
           MOVE "B" TO OC.
       END METHOD OSTEP.
       END OBJECT.
       END CLASS SUPC.
       IDENTIFICATION DIVISION.
       CLASS-ID. SUBC INHERITS FROM SUPC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS SUPC.
       END CLASS SUBC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D864OO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS SUPC
           CLASS SUBC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE SUBC.
       01 B USAGE OBJECT REFERENCE SUBC.
       01 V PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE SUPC "FSTEP" RETURNING V
           DISPLAY V
           INVOKE SUBC "FSTEP" RETURNING V
           DISPLAY V
           INVOKE SUBC "FSTEP" RETURNING V
           DISPLAY V
           INVOKE SUBC "New" RETURNING A
           INVOKE SUBC "New" RETURNING B
           INVOKE A "OSTEP" RETURNING V
           DISPLAY V
           INVOKE A "OSTEP" RETURNING V
           DISPLAY V
           INVOKE B "OSTEP" RETURNING V
           DISPLAY V
           STOP RUN.
       END PROGRAM D864OO.
