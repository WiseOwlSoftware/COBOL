      *>--- conformance-case
      *> id: floating_continuation_in_fixed_form
      *> rules: [SR-6.2.3.2-4, 2014-SR-6.2.2.1-4, SR-6.2.3.2-5,
      *>    2014-SR-6.2.2.1-5, SR-6.2.3.2-2, SR-6.3.7.3-p1,
      *>    2014-SR-6.2.2.1-2, SR-6.3.5-1, SR-6.3.5-p5,
      *>    2014-SR-6.3.4-p6, 2002-SR-6.1.2.1-4, 2002-SR-6.1.2.1-5,
      *>    2002-SR-6.1.2.1-2, 2014-SR-6.3.6.2-p1, 2002-SR-6.2.6.2-p1,
      *>    2002-SR-6.2.4-2, 2002-SR-6.2.4-p6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:6.2.3.2 SR2 to SR6 and §2023:6.3.5: literals continued
      *> with the floating indicator alone, each line of them without a
      *> comment.
      *> The control of 4 flagged tests.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONTFLT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(6) VALUE "AB"-
           "CD"-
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
