      *>--- conformance-case
      *> id: linkage-index-name-of-a-non-operand-85-ok
      *> rules: [1985-GR-X.5.1-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of linkage-index-name-of-a-non-operand-85: LK-ZE
      *> belongs to an operand of the USING phrase, and the SET
      *> statement is executed; W-A stays as it is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3LIXCM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A PIC X(4) VALUE "ABCD".
       01  W-Z PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
       P0.
           CALL "P3LIXCS" USING W-A W-Z.
           DISPLAY W-A.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3LIXCS.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-A PIC X(4).
       01  LK-Z.
           05  LK-ZE PIC X OCCURS 4 TIMES INDEXED BY LK-ZX.
       PROCEDURE DIVISION USING LK-A LK-Z.
       P1.
           SET LK-ZX TO 2.
           EXIT PROGRAM.
       END PROGRAM P3LIXCS.
       END PROGRAM P3LIXCM.
