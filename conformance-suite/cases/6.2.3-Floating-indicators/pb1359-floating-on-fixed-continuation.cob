      *>--- conformance-case
      *> id: pb1359-floating-on-fixed-continuation
      *> rules: [SR-6.2.3.2-5, 2014-SR-6.2.2.1-5, 2002-SR-6.1.2.1-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb1359-floating-on-fixed-continuation-control
      *> source-format: fixed
      *>---
      *> §2023:6.2.3.2 SR5: "A floating literal continuation indicator
      *> shall not be specified on a line that contains a fixed literal
      *> continuation indicator." The marked line has both: it ends the
      *> literal that the fixed indicator continues, and begins another
      *> one that the floating indicator continues. So no literal is
      *> continued with two forms, which SR4 forbids.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONTFLT.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "AB                                                  
<<    -    "CD" "EF"-
           "GH".
           STOP RUN.
