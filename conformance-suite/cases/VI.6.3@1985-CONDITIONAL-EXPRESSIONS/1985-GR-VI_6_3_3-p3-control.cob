      *>--- conformance-case
      *> id: 1985-GR-VI_6_3_3-p3-control
      *> rules: [1985-GR-VI.6.3.3-p3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-GR-VI_6_3_3-p3: one NOT, and the insertion
      *> gives NOT A = 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C3INSC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A       PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF A = 1 AND NOT 2
               DISPLAY "T"
           ELSE
               DISPLAY "F"
           END-IF.
           STOP RUN.
