      *>--- conformance-case
      *> id: linkage-redefines-of-a-non-operand-85-ok
      *> rules: [1985-GR-X.5.1-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of linkage-redefines-of-a-non-operand-85: LK-ZR
      *> redefines an operand of the USING phrase, so the MOVE gives
      *> LK-A its content.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3LRDCM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A PIC X(4) VALUE "ABCD".
       01  W-Z PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
       P0.
           CALL "P3LRDCS" USING W-A W-Z.
           DISPLAY W-A.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3LRDCS.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-A PIC X(4).
       01  LK-Z PIC X(4).
       01  LK-ZR REDEFINES LK-Z PIC X(4).
       PROCEDURE DIVISION USING LK-A LK-Z.
       P1.
           MOVE LK-ZR TO LK-A.
           EXIT PROGRAM.
       END PROGRAM P3LRDCS.
       END PROGRAM P3LRDCM.
