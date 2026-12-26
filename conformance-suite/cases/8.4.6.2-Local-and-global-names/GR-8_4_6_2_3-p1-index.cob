      *>--- conformance-case
      *> id: GR-8_4_6_2_3-p1-index
      *> rules: [GR-8.4.6.2.3-p1, 2014-GR-8.4.5.1.2-p1,
      *>    2002-GR-8.4.5.1.2-p1, 1985-GR-X.1.3.8.3-p1, 2014-GR-8.6-p1,
      *>    2002-GR-8.6-p1, GR-8.6.1-p1]
      *> flag: {kind: syntax, at: {from: 85}, why: "an undeclared name is found at compile time"}
      *> control: GR-8_4_6_2_3-p1-index-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.2.3: the index-name of a table that is not global is local.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. I3O.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 T PIC X OCCURS 3 INDEXED BY IX.
       PROCEDURE DIVISION.
       M.
           CONTINUE.
           CALL "I3M".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. I3M.
       PROCEDURE DIVISION.
       M.
           CONTINUE.
           CALL "I3D".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. I3D.

       PROCEDURE DIVISION.
       M.
<<         SET IX TO 2.
           EXIT PROGRAM.
       END PROGRAM I3D.
       END PROGRAM I3M.
       END PROGRAM I3O.
