      *>--- conformance-case
      *> id: external-record-name-two-programs-down-85-control
      *> rules: [1985-SR-IV.4.3.8.1-p2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of external-record-name-two-programs-down-85: the
      *> item of GRP-B has a name of its own (§1985:IV.4.3.8.1 p2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M609YA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC-A PIC X EXTERNAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "M609YB".
           DISPLAY "OK".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M609YB.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "M609YC".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M609YC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GRP-B EXTERNAL.
           05  REC-C PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           EXIT PROGRAM.
       END PROGRAM M609YC.
       END PROGRAM M609YB.
       END PROGRAM M609YA.
