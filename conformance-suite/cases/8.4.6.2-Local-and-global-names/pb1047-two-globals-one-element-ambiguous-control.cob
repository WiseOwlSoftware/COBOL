      *>--- conformance-case
      *> id: pb1047-two-globals-one-element-ambiguous-control
      *> rules: [GR-8.4.6.2.1-3, 2014-GR-8.4.5.1-3, 2002-GR-8.4.5.1-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb1047-two-globals-one-element-ambiguous:
      *> the reference is qualified by the second record, so it
      *> identifies one item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108XA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1 GLOBAL.
          05 X PIC X(3) VALUE "G1X".
       01 G2 GLOBAL.
          05 X PIC X(3) VALUE "G2X".
       PROCEDURE DIVISION.
       P-MAIN.
           CALL "M108XB"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108XB.
       PROCEDURE DIVISION.
       P-MAIN.
           DISPLAY "X=" X OF G2
           EXIT PROGRAM.
       END PROGRAM M108XB.
       END PROGRAM M108XA.
