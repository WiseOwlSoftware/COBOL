      *>--- conformance-case
      *> id: move-corr-elementary-sender
      *> rules: [SR-14.9.25.3-12]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: move-corr-elementary-operand-control
      *>---
      *> §2023:14.9.25.3 SR12: "Identifier-3 and identifier-4 shall
      *> specify group data items and shall not be reference-modified."
      *> E, the sender, is elementary.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVCES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 A1 PIC X.
       01 G2.
          05 A1 PIC X.
       01 E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE CORRESPONDING E TO G2.
           DISPLAY "DONE".
           STOP RUN.
