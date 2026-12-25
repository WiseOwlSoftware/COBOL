      *>--- conformance-case
      *> id: pb5924-proc-div-using-working-storage-85
      *> rules: [1985-SR-X.5.1-p4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5924-proc-div-using-ok-85
      *>---
      *> §1985:X.5.1 p4: "Data-name-1 must be defined as a level 01
      *> entry or a level 77 entry in the Linkage Section."
      *> WS-Y is an item of the Working-Storage Section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USGMAINW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A PIC X(4) VALUE "ABCD".
       01  W-B PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
       P1.
           CALL "USGSUBW" USING W-A W-B.
           STOP RUN.
       END PROGRAM USGMAINW.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USGSUBW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-Y PIC X(4) VALUE "SSSS".
       LINKAGE SECTION.
       01  LK-A PIC X(4).
       01  LK-B PIC X(4).
       PROCEDURE DIVISION USING LK-A
<<         WS-Y.
       P2.
           DISPLAY LK-A.
           EXIT PROGRAM.
       END PROGRAM USGSUBW.
