      *>--- conformance-case
      *> id: GR-8_4_6_2_4-p1-local
      *> rules: [GR-8.4.6.2.4-p1]
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.2.4: the record-key-name of a file without GLOBAL is
      *> local. Control: GR-8_4_6_2_4-p1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN "RL.DAT" INDEXED ACCESS DYNAMIC
             RECORD KEY SKEY SOURCE IS K1 K2.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FR GLOBAL.
         05 K1 PIC X(2).
         05 KD PIC X(2).
         05 K2 PIC X(2).
       PROCEDURE DIVISION.
       M.
           CALL "INN".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INN.
       PROCEDURE DIVISION.
       M.
           DISPLAY SKEY.
           EXIT PROGRAM.
       END PROGRAM INN.
       END PROGRAM OUTP.
