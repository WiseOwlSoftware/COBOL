      *>--- conformance-case
      *> id: linkage-renames-of-a-non-operand-85-ok
      *> rules: [1985-GR-X.5.1-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of linkage-renames-of-a-non-operand-85: LK-ZR
      *> renames items of an operand of the USING phrase, so the MOVE
      *> gives LK-A their content.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3LRNCM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A PIC X(4) VALUE "ABCD".
       01  W-Z PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
       P0.
           CALL "P3LRNCS" USING W-A W-Z.
           DISPLAY W-A.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3LRNCS.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-A PIC X(4).
       01  LK-Z.
           05  LK-Z1 PIC X(2).
           05  LK-Z2 PIC X(2).
       66  LK-ZR RENAMES LK-Z1 THRU LK-Z2.
       PROCEDURE DIVISION USING LK-A LK-Z.
       P1.
           MOVE LK-ZR TO LK-A.
           EXIT PROGRAM.
       END PROGRAM P3LRNCS.
       END PROGRAM P3LRNCM.
