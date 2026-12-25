      *>--- conformance-case
      *> id: external-record-name-in-an-outer-program-85-control
      *> rules: [1985-SR-IV.4.3.8.1-p2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of external-record-name-in-an-outer-program-85: the
      *> same program, the item of GRP-A with a name of its own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTCCO85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP-A EXTERNAL.
          05 REC-A PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "EXTCCI85".
           DISPLAY "OK".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTCCI85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-B PIC X EXTERNAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           EXIT PROGRAM.
       END PROGRAM EXTCCI85.
       END PROGRAM EXTCCO85.
