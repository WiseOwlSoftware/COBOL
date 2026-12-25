      *>--- conformance-case
      *> id: multiply-by-a-numeric-edited-item
      *> rules: [1985-SR-VI.6.20.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: multiply-by-a-numeric-edited-item-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.20.3 SR1: "Each identifier must refer to a numeric
      *> elementary item, except that in format 2 each identifier
      *> following the word GIVING must refer to either an elementary
      *> numeric item or an elementary numeric edited item."
      *> ED is a numeric edited item and identifier-2 of format 1. In
      *> the control it follows GIVING, where the exception admits it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MPYEDO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(2) VALUE 3.
       01  ED PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 4 TO ED.
<<         MULTIPLY N BY ED.
           DISPLAY ED.
           STOP RUN.
