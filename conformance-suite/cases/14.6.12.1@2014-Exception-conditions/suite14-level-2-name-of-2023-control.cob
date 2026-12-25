      *>--- conformance-case
      *> id: suite14-level-2-name-of-2023-control
      *> rules: [2014-GR-14.6.12.1-p5]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1 p5: "Level-2 consists of the exception-names
      *> EC-ARGUMENT, EC-BOUND, EC-DATA"
      *> The control of suite14-level-2-name-of-2023: the USE statement
      *> names EC-DATA, which is on the list.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M503LC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION. USE AFTER EXCEPTION CONDITION EC-DATA.
       D-P.
           DISPLAY "E".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE "A" TO X
           DISPLAY X
           STOP RUN.
