      *>--- conformance-case
      *> id: SR-8_4_6_11-p1
      *> rules: [SR-8.4.6.11-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.11: a property-name declared in the REPOSITORY of a
      *> containing source element.
       IDENTIFICATION DIVISION.
       CLASS-ID. PR1C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PR1C.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 VAL PIC 9 PROPERTY VALUE 4.
       END FACTORY.
       END CLASS PR1C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PR1O.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PR1C
           PROPERTY VAL.
       PROCEDURE DIVISION.
       M.
           CALL "PR1I".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PR1I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC 9.
       PROCEDURE DIVISION.
       M.
           MOVE VAL OF PR1C TO D DISPLAY D.
           EXIT PROGRAM.
       END PROGRAM PR1I.
       END PROGRAM PR1O.
