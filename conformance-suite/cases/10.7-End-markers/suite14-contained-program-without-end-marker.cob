      *>--- conformance-case
      *> id: suite14-contained-program-without-end-marker
      *> rules: [SR-10.7.3-1, 2014-SR-10.7.2-1, 2002-SR-10.6.2-1,
      *>    1985-GR-X.2.5.4-1, 1985-SR-X.2.3.2-1]
      *> flag: {kind: syntax, at: {from: 85}, unclosed: "the contained
      *>    program W62EHL92 has no end marker", why: "the rule
      *>    asks for a header in the source text, and it is absent"}
      *> control: suite14_contained_program_with_end_marker
      *> source-format: fixed
      *>---
      *> §2014:10.7.2 SR1: "An end marker shall be present in every
      *> source unit that contains, is contained in, or precedes another
      *> source unit."
      *> The contained program has no end marker; the only one in the
      *> source unit names the containing program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W62EHL9.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "W62EHL92"
           STOP RUN.
       IDENTIFICATION DIVISION.
<<     PROGRAM-ID. W62EHL92.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "INNER".
       END PROGRAM W62EHL9.
