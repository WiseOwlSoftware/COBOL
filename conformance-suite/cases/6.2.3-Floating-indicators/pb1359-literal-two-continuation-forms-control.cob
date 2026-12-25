      *>--- conformance-case
      *> id: pb1359-literal-two-continuation-forms-control
      *> rules: [SR-6.2.3.2-4, 2014-SR-6.2.2.1-4, 2002-SR-6.1.2.1-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb1359-literal-two-continuation-forms:
      *> the same program without the violation. It marks a line that
      *> holds the same element.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONTFLTK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(80) VALUE "ABCD                                 
<<    -    "EF".
       01 N PIC N(4) VALUE N"AB"-
           "CD".
       01 Q PIC X(5) VALUE "CLOSE".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY X
           DISPLAY Q
           IF N = N"ABCD"
               DISPLAY "NATIONAL"
           END-IF
           STOP RUN.
