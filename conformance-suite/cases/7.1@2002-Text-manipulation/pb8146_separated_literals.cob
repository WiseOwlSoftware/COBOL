      *>--- conformance-case
      *> id: pb8146_separated_literals
      *> rules: [2002-SR-7.1-p2,
      *>     SR-8.3.5-5,
      *>     2002-SR-8.3.2-5,
      *>     2014-SR-8.3.2-5, 2014-SR-7.2-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.1 (§2002:7.1; §2014:7.2): "The following elements
      *> and the separators required to distinguish them shall be
      *> syntactically correct in the initial source text and library
      *> text". The control of the pb8146 refusals: the same literals
      *> with their separators, in a false path, in a nested one, in
      *> directives (a parenthesis is beside a literal by right), in
      *> pseudo-text and in replaced text. PAGE has comment-text, which
      *> holds no literal. It displays OK, A and Q.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8146C.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF 1 = 2
           DISPLAY "AB".
       >>IF 1 = 1
           DISPLAY "C", "D"; "E" ZZ1.
       >>END-IF
       >>END-IF
       >>DEFINE VA AS "A"
       >>IF ("A" = VA) AND VA = "A"
           DISPLAY "OK".
       >>END-IF
       >>PAGE"X"
           REPLACE ==TAG== BY ==== =="B"== BY =="Q"==.
           DISPLAY TAG "A".
           DISPLAY "B".
           REPLACE OFF.
           STOP RUN.
