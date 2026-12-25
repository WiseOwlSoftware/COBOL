      *>--- conformance-case
      *> id: pb5924-proc-div-using-redefines-85
      *> rules: [1985-SR-X.5.1-p4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5924-proc-div-using-ok-85
      *>---
      *> §1985:X.5.1 p4: "The data description entry for data-name-1
      *> must not contain a REDEFINES clause."
      *> The entry of LK-R holds a REDEFINES clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USGMAINR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A PIC X(4) VALUE "ABCD".
       01  W-B PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
       P1.
           CALL "USGSUBR" USING W-A W-B.
           STOP RUN.
       END PROGRAM USGMAINR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USGSUBR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-Y PIC X(4) VALUE "SSSS".
       LINKAGE SECTION.
       01  LK-A PIC X(4).
       01  LK-R REDEFINES LK-A PIC X(4).
       PROCEDURE DIVISION USING LK-A
<<         LK-R.
       P2.
           DISPLAY LK-A.
           EXIT PROGRAM.
       END PROGRAM USGSUBR.
