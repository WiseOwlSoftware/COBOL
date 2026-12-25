      *>--- conformance-case
      *> id: file-status-numeric
      *> rules: [SR-12.4.5.8.3-2, 2014-SR-12.4.4.7.2-2,
      *>    2002-SR-12.3.4.7.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: file-status-numeric-control
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.8.3 SR2 (§2014:12.4.4.7.2 SR2; §2002:12.3.4.7.2
      *> SR2 has "shall be a"): "Data-name-1 shall reference a
      *> two-character data item of the category alphanumeric". W-ST is
      *> two characters long in the working-storage section, but PIC 99
      *> makes it numeric.
      *> Fails if every two-character item with USAGE DISPLAY is taken.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M420FSN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m420fsn.dat"
               ORGANIZATION IS SEQUENTIAL
<<             FILE STATUS IS W-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  W-ST PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "CONTROL".
           STOP RUN.
