      *>--- conformance-case
      *> id: 2014-GR-8_4_5_1-3-2
      *> rules: [2014-GR-8.4.5.1-3, GR-8.4.6.2.1-3, 2002-GR-8.4.5.1-3]
      *> flag: {kind: syntax, at: {from: 2002}, why: "a reference that
      *>    names no single item is found at compile time"}
      *> control: 2014-GR-8_4_5_1-3-2-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.2.1 GR3: "If more than one item is identified, no
      *> more than one of them may have a name local to source element
      *> B." The marked X of the contained program identifies the X of
      *> G1 and the X of G2, both local to it, and the global X of the
      *> program that contains it.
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
<<         DISPLAY X.
           EXIT PROGRAM.
       END PROGRAM S11IB.
       END PROGRAM S11OA.
