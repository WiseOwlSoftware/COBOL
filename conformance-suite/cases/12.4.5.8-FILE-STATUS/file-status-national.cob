      *>--- conformance-case
      *> id: file-status-national
      *> rules: [SR-12.4.5.8.3-2, 2014-SR-12.4.4.7.2-2,
      *>    2002-SR-12.3.4.7.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: file-status-numeric-control
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.8.3 SR2 (§2014:12.4.4.7.2 SR2; §2002:12.3.4.7.2
      *> SR2 has "shall be a"): "Data-name-1 shall reference a
      *> two-character data item of the category alphanumeric". W-ST
      *> has two characters and is of category national. Fails if every
      *> item of two characters that is not numeric is taken.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M28FSN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m28fsn.dat"
               ORGANIZATION IS SEQUENTIAL
<<             FILE STATUS IS W-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  W-ST PIC N(2).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "CONTROL".
           STOP RUN.
