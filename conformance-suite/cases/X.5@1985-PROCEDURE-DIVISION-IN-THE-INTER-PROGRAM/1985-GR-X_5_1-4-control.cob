      *>--- conformance-case
      *> id: 1985-GR-X_5_1-4-control
      *> rules: [1985-GR-X.5.1-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-GR-X_5_1-4: the same program without the
      *> violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LKREFMC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A PIC X(4) VALUE "ABCD".
       01  W-B PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
       P0.
           CALL "LKREFS" USING W-A W-B.
           DISPLAY W-A " " W-B.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LKREFS.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-A PIC X(4).
       01  LK-B PIC X(4).
       PROCEDURE DIVISION USING LK-A LK-B.
       P1.
           MOVE LK-A TO LK-B.
           EXIT PROGRAM.
       END PROGRAM LKREFS.
       END PROGRAM LKREFMC.
