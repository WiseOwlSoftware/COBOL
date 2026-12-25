      *>--- conformance-case
      *> id: pb5924-index-name-qualified-subscript-85-control
      *> rules: [1985-GR-X.1.3.8.3-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5924-index-name-qualified-subscript-85: the
      *> same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IXQUAL2C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GRP.
           05  TBL OCCURS 3 TIMES INDEXED BY IX PIC X.
       PROCEDURE DIVISION.
       P1.
           MOVE "ABC" TO GRP.
           SET IX TO 2.
           DISPLAY TBL (IX).
           STOP RUN.
