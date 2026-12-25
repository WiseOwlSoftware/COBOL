      *>--- conformance-case
      *> id: subscript-all-of-a-condition-name-85-control
      *> rules: [1985-SR-IV.4.3.8.2.3-7]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of subscript-all-of-a-condition-name-85: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALLCND85-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          02 E PIC X OCCURS 3.
             88 E-ON VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE ALL "A" TO G.
           IF E-ON (1) DISPLAY "ON".
           DISPLAY "OK".
           STOP RUN.
