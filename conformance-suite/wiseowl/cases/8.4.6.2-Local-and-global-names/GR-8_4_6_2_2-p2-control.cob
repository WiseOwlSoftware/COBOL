      *>--- conformance-case
      *> id: GR-8_4_6_2_2-p2-control
      *> rules: [GR-8.4.6.2.2-p2, 2014-GR-8.4.5.1.1-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.2.2. Control of GR-8_4_6_2_2-p2: KK is GLOBAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2O.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 KK CONSTANT IS GLOBAL AS 5.
       PROCEDURE DIVISION.
       M.
           CALL "C2I".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ZZZ PIC X.

       PROCEDURE DIVISION.
       M.
           DISPLAY KK.
           EXIT PROGRAM.
       END PROGRAM C2I.
       END PROGRAM C2O.
