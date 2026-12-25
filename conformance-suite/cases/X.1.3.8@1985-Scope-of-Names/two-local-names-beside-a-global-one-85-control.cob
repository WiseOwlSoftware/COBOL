      *>--- conformance-case
      *> id: two-local-names-beside-a-global-one-85-control
      *> rules: [1985-GR-X.1.3.8.2-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of two-local-names-beside-a-global-one-85: the
      *> reference is qualified, so the X of G1 alone is identified. The X
      *> of G2 and the global one keep their values.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M21XCO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X IS GLOBAL PIC X VALUE "O".
       PROCEDURE DIVISION.
       OUTER-P.
           CALL "M21XCI".
           DISPLAY "OUTER " X.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M21XCI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  X PIC X VALUE "1".
       01  G2.
           05  X PIC X VALUE "2".
       PROCEDURE DIVISION.
       INNER-P.
           MOVE "A" TO X OF G1.
           DISPLAY "INNER " G1 G2.
           EXIT PROGRAM.
       END PROGRAM M21XCI.
       END PROGRAM M21XCO.
