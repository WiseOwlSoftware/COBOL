      *>--- conformance-case
      *> id: 2014-GR-8_4_5_1-3-2-control
      *> rules: [2014-GR-8.4.5.1-3, GR-8.4.6.2.1-3, 2002-GR-8.4.5.1-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.2.1 GR3 a: X OF G2 is one item of the contained
      *> program. The control of 2014-GR-8_4_5_1-3-2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S11OA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X GLOBAL PIC X(5) VALUE "OUTER".
       PROCEDURE DIVISION.
           CALL "S11IB".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S11IB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
           05 X PIC X(5) VALUE "ONE".
       01 G2.
           05 X PIC X(5) VALUE "TWO".
       PROCEDURE DIVISION.
           DISPLAY X OF G2.
           EXIT PROGRAM.
       END PROGRAM S11IB.
       END PROGRAM S11OA.
