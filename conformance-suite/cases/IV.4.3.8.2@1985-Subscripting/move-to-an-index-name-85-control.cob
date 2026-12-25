      *>--- conformance-case
      *> id: move-to-an-index-name-85-control
      *> rules: [1985-GR-IV.4.3.8.2.4-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of move-to-an-index-name-85: the same program with
      *> the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IXMOVE-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T VALUE "AB".
          05 E PIC X OCCURS 2 TIMES INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET IX TO 2.
           DISPLAY E (IX).
           STOP RUN.
