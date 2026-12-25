      *>--- conformance-case
      *> id: pb1492-national-literal-fixed-continuation-control
      *> rules: [SR-6.3.5-1, SR-6.3.5-p5, 2014-SR-6.3.4-p6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb1492-national-literal-fixed-continuation:
      *> the literal is alphanumeric. The control marks the same fixed
      *> continuation indicator.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONTFLTK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(6) VALUE "AB"-
           "CD"-
           "EF".
       01 N PIC X(80) VALUE "AB 
<<    -    "CD".
       01 Q PIC X(5) VALUE "CLOSE".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY X
           DISPLAY Q
           IF N NOT = SPACES
               DISPLAY "CONTINUED"
           END-IF
           STOP RUN.
