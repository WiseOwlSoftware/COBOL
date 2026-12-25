      *>--- conformance-case
      *> id: subscript-index-name-of-another-table-control
      *> rules: [1985-SR-IV.4.3.8.2.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of
      *> subscript-index-name-of-another-table:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDXOTH-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          02 R OCCURS 3 INDEXED BY IR.
             03 E PIC X VALUE "A".
       01 H.
          02 S OCCURS 3 INDEXED BY IS1.
             03 F PIC X VALUE "B".
       01 X PIC X VALUE SPACE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET IR IS1 TO 1
           MOVE E (IR) TO X
           DISPLAY "OK".
           STOP RUN.
