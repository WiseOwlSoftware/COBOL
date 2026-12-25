      *>--- conformance-case
      *> id: open-no-rewind-in-the-input-group
      *> rules: [2002-SR-14.8.26.2-5, 2014-SR-14.9.26.2-5,
      *>    SR-14.9.27.3-6]
      *> accept: {from: 2002}
      *> requires: [A.3-33, A.3-34]
      *> source-format: fixed
      *>---
      *> The control of open-no-rewind-in-the-extend-group: NO REWIND
      *> stands in the group with the INPUT phrase. The file is on mass
      *> storage, so the phrase is ignored and its status is 07
      *> (§2002:14.8.26.3 GR9); G is opened without the phrase, 00.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPNRG2C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "opnrgf.dat" FILE STATUS IS SF.
           SELECT G ASSIGN TO "opnrgg.dat" FILE STATUS IS SG.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       FD  G.
       01  S PIC X(4).
       WORKING-STORAGE SECTION.
       01  SF PIC XX.
       01  SG PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F G.
           CLOSE F G.
           OPEN INPUT F WITH NO REWIND EXTEND G.
           DISPLAY "INPUT " SF.
           DISPLAY "EXTEND " SG.
           CLOSE F G.
           STOP RUN.
