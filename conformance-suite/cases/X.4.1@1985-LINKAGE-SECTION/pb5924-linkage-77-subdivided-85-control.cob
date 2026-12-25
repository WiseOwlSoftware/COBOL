      *>--- conformance-case
      *> id: pb5924-linkage-77-subdivided-85-control
      *> rules: [1985-SR-X.4.1.2-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5924-linkage-77-subdivided-85: the same
      *> program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LK77MC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-B PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
       P1.
           CALL "LK77S" USING W-B.
           STOP RUN.
       END PROGRAM LK77MC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LK77S.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-B.
           05  LK-B1 PIC X(4).
       PROCEDURE DIVISION USING LK-B.
       P2.
           DISPLAY LK-B.
           EXIT PROGRAM.
       END PROGRAM LK77S.
