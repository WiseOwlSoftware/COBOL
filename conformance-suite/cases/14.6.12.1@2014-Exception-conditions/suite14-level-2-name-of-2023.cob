      *>--- conformance-case
      *> id: suite14-level-2-name-of-2023
      *> rules: [2014-GR-14.6.12.1-p5]
      *> flag: {kind: syntax, at: [2014], why: "the list of names is closed, and the name in the USE statement is not on it"}
      *> control: suite14-level-2-name-of-2023-control
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1 p5: "Level-2 consists of the exception-names
      *> EC-ARGUMENT, EC-BOUND, EC-DATA"
      *> EC-EXTERNAL is a level-2 name of the 2023 standard. The list of
      *> 2014 does not hold it, so a USE statement of 2014 that names it
      *> is refused. Fails if the exception-names of 2023 are accepted
      *> at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WGYVK52.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
<<     D-SEC SECTION. USE AFTER EXCEPTION CONDITION EC-EXTERNAL.
       D-P.
           DISPLAY "E".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE "A" TO X
           DISPLAY X
           STOP RUN.
