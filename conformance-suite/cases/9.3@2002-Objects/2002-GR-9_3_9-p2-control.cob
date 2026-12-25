      *>--- conformance-case
      *> id: 2002-GR-9_3_9-p2-control
      *> rules: [2002-GR-9.3.9-p2, 2014-GR-9.3.9-p2, 2014-SR-9.3.9-p5,
      *>    GR-9.3.9-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2002-GR-9_3_9-p2: the same program without the
      *> violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. BASECLSK.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BASE-ITEM PIC X(4) VALUE "BASE".
       END OBJECT.
       END CLASS BASECLSK.
       IDENTIFICATION DIVISION.
       CLASS-ID. SUBCLSK INHERITS FROM BASECLSK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASECLSK.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SUB-ITEM PIC X(4) VALUE "SUB ".
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW-IT.
       PROCEDURE DIVISION.
           DISPLAY SUB-ITEM.
       END METHOD SHOW-IT.
       END OBJECT.
       END CLASS SUBCLSK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BASECLSMK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM BASECLSMK.
