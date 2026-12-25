      *>--- conformance-case
      *> id: pb1359-literal-two-continuation-forms
      *> rules: [SR-6.2.3.2-4, 2014-SR-6.2.2.1-4, 2002-SR-6.1.2.1-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb1359-literal-two-continuation-forms-control
      *> source-format: fixed
      *>---
      *> §2023:6.2.3.2 SR4: "A given literal shall not be continued with
      *> more than one form of continuation." The lines before end with
      *> the floating indicator, the marked one has the fixed indicator.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONTFLT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(6) VALUE "AB"-
           "CD"-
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
