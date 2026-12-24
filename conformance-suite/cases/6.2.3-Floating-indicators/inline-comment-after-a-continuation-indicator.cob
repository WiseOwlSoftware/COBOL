      *>--- conformance-case
      *> id: inline-comment-after-a-continuation-indicator
      *> rules: [SR-6.2.3.2-2, SR-6.3.7.3-p1, 2014-SR-6.2.2.1-2,
      *>    2002-SR-6.1.2.1-2, 2014-SR-6.3.6.2-p1, 2002-SR-6.2.6.2-p1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: floating_continuation_in_fixed_form
      *> source-format: fixed
      *>---
      *> §2023:6.2.3.2 SR2 b): the floating comment indicator of an
      *> inline comment may not stand "following a floating literal
      *> continuation indicator".
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONTFLT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(6) VALUE "AB"-
<<         "CD"- *> COMMENT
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
