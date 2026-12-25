      *>--- conformance-case
      *> id: 1985-SR-VI_6_27_3-7
      *> rules: [1985-SR-VI.6.27.3-7]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-VI_6_27_3-7-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.27.3 SR7: "Identifier-1 must not be reference
      *> modified." SRC is reference modified.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WBUF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SRC PIC X(5) VALUE "AB,CD".
       01  T1 PIC X(5).
       01  T2 PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
<<         UNSTRING SRC (1:5) DELIMITED BY "," INTO T1 T2.
           DISPLAY "[" T1 "][" T2 "]".
           STOP RUN.
