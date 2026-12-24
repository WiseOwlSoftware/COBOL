      *>--- conformance-case
      *> id: pb1690-directive-after-program-text-fixed
      *> rules: [SR-7.3.3-2, 2014-SR-7.3.2-2, 2002-SR-7.2.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: define_directive_on_one_line
      *> source-format: fixed
      *>---
      *> §2023:7.3.3 SR2: "A compiler directive shall be preceded only
      *> by zero, one, or more space characters." On the marked line a
      *> statement stands before it.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEFLINE.
       PROCEDURE DIVISION.
       MAIN-P.
<<         DISPLAY "FIRST" >>DEFINE XX AS "ABCD"
       >>IF XX = "ABCD"
           DISPLAY "SECOND"
       >>END-IF
           STOP RUN.
