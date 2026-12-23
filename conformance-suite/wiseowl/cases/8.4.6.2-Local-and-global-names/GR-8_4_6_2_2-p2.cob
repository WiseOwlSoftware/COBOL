      *>--- conformance-case
      *> id: GR-8_4_6_2_2-p2
      *> rules: [GR-8.4.6.2.2-p2, 2014-GR-8.4.5.1.1-p2]
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.2.2: a constant-name without GLOBAL is local.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2O.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 KK CONSTANT AS 5.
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
