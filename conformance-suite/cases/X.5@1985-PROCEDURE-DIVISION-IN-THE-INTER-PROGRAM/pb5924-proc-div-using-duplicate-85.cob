      *>--- conformance-case
      *> id: pb5924-proc-div-using-duplicate-85
      *> rules: [1985-SR-X.5.1-p4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5924-proc-div-using-ok-85
      *>---
      *> §1985:X.5.1 p4: "A particular user-defined word may not appear
      *> more than once as data-name-1."
      *> LK-A is written twice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USGMAIND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A PIC X(4) VALUE "ABCD".
       01  W-B PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
       P1.
           CALL "USGSUBD" USING W-A W-B.
           STOP RUN.
       END PROGRAM USGMAIND.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USGSUBD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-Y PIC X(4) VALUE "SSSS".
       LINKAGE SECTION.
       01  LK-A PIC X(4).
       01  LK-B PIC X(4).
       PROCEDURE DIVISION USING LK-A
<<         LK-A.
       P2.
           DISPLAY LK-A.
           EXIT PROGRAM.
       END PROGRAM USGSUBD.
