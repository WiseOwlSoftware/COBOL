      *>--- conformance-case
      *> id: 2014-GR-9_3_5_2-6-9-control
      *> rules: [2014-GR-9.3.5.2-6, 2014-GR-9.3.8.1.2-6, GR-9.3.8.2.3-6]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> The control of 2014-GR-9_3_5_2-6-9: the same program without
      *> the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. BA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X DYNAMIC LENGTH LIMIT 8.
       PROCEDURE DIVISION RETURNING P.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS BA.
       IDENTIFICATION DIVISION.
       CLASS-ID. SB INHERITS FROM BA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X DYNAMIC LENGTH LIMIT 8.
       PROCEDURE DIVISION RETURNING P.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS SB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM MAINP.
