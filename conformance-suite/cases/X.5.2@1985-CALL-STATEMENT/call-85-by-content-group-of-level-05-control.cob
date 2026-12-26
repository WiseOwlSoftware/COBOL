      *>--- conformance-case
      *> id: call-85-by-content-group-of-level-05-control
      *> rules: [1985-SR-X.5.2.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of call-85-by-content-group-of-level-05: the
      *> second operand is REC, a group of level 01.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALCONK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  FIRST-OP PIC X VALUE "F".
       01  REC.
           05  GRP.
               10  FLD-A PIC X VALUE "A".
               10  FLD-B PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "CALCONL" USING BY CONTENT FIRST-OP REC.
           STOP RUN.
       END PROGRAM CALCONK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALCONL.
       DATA DIVISION.
       LINKAGE SECTION.
       01  K PIC X.
       01  L PIC X(2).
       PROCEDURE DIVISION USING K L.
       S-P.
           DISPLAY "IN " K L.
           EXIT PROGRAM.
       END PROGRAM CALCONL.
