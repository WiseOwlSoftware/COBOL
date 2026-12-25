      *>--- conformance-case
      *> id: SR-8_4_6_1-p4-structure
      *> rules: [SR-8.4.6.1-p4, 2014-SR-8.4.5-p5]
      *> flag: {kind: syntax, at: {from: 2014}, why: "a name that is not
      *>    declared for the program is found at compile time"}
      *> control: SR-8_4_6_1-p4-structure-control
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.1 p4, §2014:8.4.5 p5: the names of these types that
      *> a configuration section declares "may be referenced only by
      *> statements and entries either in that source element that
      *> contains a configuration section or in any source element
      *> contained within that source element". The marked line of
      *> CFGTWO references DS-ONE, which CFGONE declares.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CFGONE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DYNAMIC LENGTH STRUCTURE DS-ONE IS PREFIXED.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "CFGTWO"
           STOP RUN.
       END PROGRAM CFGONE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CFGTWO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DYNAMIC LENGTH STRUCTURE DS-TWO IS PREFIXED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  X PIC X DYNAMIC LENGTH DS-ONE.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO X
           DISPLAY "[" X "]"
           GOBACK.
       END PROGRAM CFGTWO.
