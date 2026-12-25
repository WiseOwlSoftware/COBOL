      *>--- conformance-case
      *> id: 1985-SR-VI_6_27_3-7-control
      *> rules: [1985-SR-VI.6.27.3-7]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.27.3 SR7: "Identifier-1 must not be reference
      *> modified." The program without the violation; the control of
      *> 1985-SR-VI_6_27_3-7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WBUC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SRC PIC X(5) VALUE "AB,CD".
       01  T1 PIC X(5).
       01  T2 PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           UNSTRING SRC DELIMITED BY "," INTO T1 T2.
           DISPLAY "[" T1 "][" T2 "]".
           STOP RUN.
