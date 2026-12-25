      *>--- conformance-case
      *> id: 1985-SR-VI_6_23_3-2-control
      *> rules: [1985-SR-VI.6.23.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> Control of 1985-SR-VI_6_23_3-2: identifier-2 is an elementary
      *> item described as an integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETTS2C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
           05 ELT PIC X OCCURS 5 TIMES INDEXED BY IX.
       01 NUM PIC 99 VALUE 3.
       01 FRC PIC 99 VALUE 3.
       PROCEDURE DIVISION.
       P1.
           SET IX TO FRC.
           SET NUM TO IX.
           DISPLAY "DONE".
           STOP RUN.
