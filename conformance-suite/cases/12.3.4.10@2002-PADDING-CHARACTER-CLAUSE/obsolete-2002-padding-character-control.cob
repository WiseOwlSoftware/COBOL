      *>--- conformance-case
      *> id: obsolete-2002-padding-character-control
      *> rules: [2002-GR-12.3.4.10-p1, 2002-DOC-B.3-9]
      *> accept: [2002]
      *> requires: [padding-character-removed-2014]
      *> source-format: fixed
      *>---
      *> The control of obsolete-2002-padding-character: the program
      *> without the obsolete element, which has the place marked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "OBSF1"
<<         ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
