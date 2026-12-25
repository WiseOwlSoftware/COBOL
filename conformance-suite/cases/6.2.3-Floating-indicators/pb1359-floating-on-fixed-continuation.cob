      *>--- conformance-case
      *> id: pb1359-floating-on-fixed-continuation
      *> rules: [SR-6.2.3.2-5, 2014-SR-6.2.2.1-5, 2002-SR-6.1.2.1-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb1359-floating-on-fixed-continuation-control
      *> source-format: fixed
      *>---
      *> §2023:6.2.3.2 SR5: "A floating literal continuation indicator
      *> shall not be specified on a line that contains a fixed literal
      *> continuation indicator." The marked line has both.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONTFLT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(80) VALUE "AB                                         
<<    -    "CD"-
           "EF".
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
