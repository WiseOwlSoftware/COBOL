      *>--- conformance-case
      *> id: pb1492-national-literal-fixed-continuation
      *> rules: [SR-6.3.5-1, SR-6.3.5-p5, 2014-SR-6.3.4-p6,
      *>    2014-SR-6.3.4-1, 2002-SR-6.2.4-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb1492-national-literal-fixed-continuation-control
      *> source-format: fixed
      *>---
      *> §2023:6.3.5: "National literals may be continued only with a
      *> floating literal continuation indicator." The marked line
      *> continues one with the fixed indicator.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONTFLT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(6) VALUE "AB"-
           "CD"-
           "EF".
       01 N PIC N(80) VALUE N"AB                                        
<<    -    "CD".
       01 Q PIC X(5) VALUE "CLOSE".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY X
           DISPLAY Q
           IF N = N"ABCD"
               DISPLAY "NATIONAL"
           END-IF
           STOP RUN.
