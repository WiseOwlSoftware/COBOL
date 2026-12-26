      *>--- conformance-case
      *> id: GR-8_4_6_2_3-p1-index-control
      *> rules: [GR-8.4.6.2.3-p1, 2014-GR-8.4.5.1.2-p1,
      *>    1985-GR-X.1.3.8.3-p1, 1985-SR-VI.5.8.3-9,
      *>    2002-SR-13.16.36.2-17, 2014-SR-13.18.38.2-18,
      *>    SR-13.18.38.3-18]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.2.3. Control of GR-8_4_6_2_3-p1-index: the table is GLOBAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. I3O.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G IS GLOBAL.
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
           SET IX TO 2.
           EXIT PROGRAM.
       END PROGRAM I3D.
       END PROGRAM I3M.
       END PROGRAM I3O.
