      *>--- conformance-case
      *> id: SR-8_4_6_1-p4-structure-control
      *> rules: [SR-8.4.6.1-p4, 2014-SR-8.4.5-p5]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.1 p4, §2014:8.4.5 p5: the names of these types that
      *> a configuration section declares "may be referenced only by
      *> statements and entries either in that source element that
      *> contains a configuration section or in any source element
      *> contained within that source element". CFGONE and CFGTWO follow
      *> one another and neither contains the other; CFGTWO references
      *> its own name. The item takes the length of what is moved to it.
      *> The control of SR-8_4_6_1-p4-structure.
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
       01  X PIC X DYNAMIC LENGTH DS-TWO.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO X
           DISPLAY "[" X "]"
           GOBACK.
       END PROGRAM CFGTWO.
