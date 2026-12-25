      *>--- conformance-case
      *> id: pb5924-proc-div-using-level-05-85
      *> rules: [1985-SR-X.5.1-p4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5924-proc-div-using-ok-85
      *>---
      *> §1985:X.5.1 p4: "Data-name-1 must be defined as a level 01
      *> entry or a level 77 entry in the Linkage Section."
      *> LK-G1 is a level 05 item of the Linkage Section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USGMAIN5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A PIC X(4) VALUE "ABCD".
       01  W-B PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
       P1.
           CALL "USGSUB5" USING W-A W-B.
           STOP RUN.
       END PROGRAM USGMAIN5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USGSUB5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-Y PIC X(4) VALUE "SSSS".
       LINKAGE SECTION.
       01  LK-A PIC X(4).
       01  LK-G.
           05  LK-G1 PIC X(4).
       PROCEDURE DIVISION USING LK-A
<<         LK-G1.
       P2.
           DISPLAY LK-A.
           EXIT PROGRAM.
       END PROGRAM USGSUB5.
