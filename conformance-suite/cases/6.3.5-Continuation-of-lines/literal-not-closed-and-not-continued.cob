      *>--- conformance-case
      *> id: literal-not-closed-and-not-continued
      *> rules: [SR-6.3.5-1, 2014-SR-6.3.4-1, 2002-SR-6.2.4-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: floating_continuation_in_fixed_form
      *> source-format: fixed
      *>---
      *> §2023:6.3.5: a literal goes on over the end of its line only
      *> when the next line has the fixed continuation indicator (item
      *> 1) or the literal ends with the floating one (item 2). The
      *> marked line ends within a literal and has neither.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONTFLT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(6) VALUE "AB"-
           "CD"-
           "EF".
       01 N PIC N(4) VALUE N"AB"-
           "CD".
<<     01 Q PIC X(5) VALUE "CLOSE
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY X
           DISPLAY Q
           IF N = N"ABCD"
               DISPLAY "NATIONAL"
           END-IF
           STOP RUN.
