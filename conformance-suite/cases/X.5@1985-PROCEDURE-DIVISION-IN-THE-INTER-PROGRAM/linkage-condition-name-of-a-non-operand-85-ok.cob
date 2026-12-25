      *>--- conformance-case
      *> id: linkage-condition-name-of-a-non-operand-85-ok
      *> rules: [1985-GR-X.5.1-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of linkage-condition-name-of-a-non-operand-85:
      *> LK-Z is an operand of the USING phrase and holds the value of
      *> its condition-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3LCNCM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A PIC X(4) VALUE "ABCD".
       01  W-Z PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
       P0.
           CALL "P3LCNCS" USING W-A W-Z.
           DISPLAY W-A.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3LCNCS.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-A PIC X(4).
       01  LK-Z PIC X(4).
           88  LK-Z-ON VALUE "WXYZ".
       PROCEDURE DIVISION USING LK-A LK-Z.
       P1.
           IF LK-Z-ON MOVE "TRUE" TO LK-A.
           EXIT PROGRAM.
       END PROGRAM P3LCNCS.
       END PROGRAM P3LCNCM.
