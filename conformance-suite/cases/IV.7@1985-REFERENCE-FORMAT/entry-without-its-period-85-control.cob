      *>--- conformance-case
      *> id: entry-without-its-period-85-control
      *> rules: [1985-SR-IV.7.4-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of entry-without-its-period-85: the same program
      *> with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENTNOPER-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05 A PIC X VALUE "A". 05 B PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY G.
           STOP RUN.
