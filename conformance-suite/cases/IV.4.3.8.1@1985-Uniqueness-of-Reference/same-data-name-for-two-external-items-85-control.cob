      *>--- conformance-case
      *> id: same-data-name-for-two-external-items-85-control
      *> rules: [1985-SR-IV.4.3.8.1-p2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of same-data-name-for-two-external-items-85: the
      *> same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTOUT85-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-A PIC X EXTERNAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "EXTIN85".
           DISPLAY "OK".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXTIN85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP-B EXTERNAL.
          05 REC-B PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           EXIT PROGRAM.
       END PROGRAM EXTIN85.
       END PROGRAM EXTOUT85-C.
