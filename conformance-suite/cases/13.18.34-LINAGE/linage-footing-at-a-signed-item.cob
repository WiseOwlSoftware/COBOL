      *>--- conformance-case
      *> id: linage-footing-at-a-signed-item
      *> rules: [2002-SR-13.16.32.2-1, 2014-SR-13.18.34.2-2,
      *>    SR-13.18.34.3-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: linage-footing-at-a-signed-item-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.18.34.2 SR2 (§2023:13.18.34.3 SR2): "Data-name-1,
      *> data-name-2, data-name-3, and data-name-4 shall reference
      *> elementary unsigned numeric integer data items."
      *> (§2002:13.16.32.2 SR1 requires the same.)
      *> Data-name-2, the footing start, is a signed item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LNFTSG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P ASSIGN TO "lnftsg.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  P LINAGE IS 20 LINES
<<             WITH FOOTING AT W-S.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01  W-S PIC S9(2) VALUE 18.
       01  W-U PIC 9(2) VALUE 18.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
