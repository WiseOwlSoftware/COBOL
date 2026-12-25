      *>--- conformance-case
      *> id: pb5168-comment-entry-header-without-period
      *> rules: [1985-FMT-VI.3.2.1.1, 1985-FMT-IV.6.1.3.1,
      *>    1985-SR-III.2-p213]
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5168-comment-entry-header-without-period-control
      *> source-format: fixed
      *>---
      *> kb/Work PB5168. §1985:III.2 p213: a paragraph header is "A
      *> reserved word, followed by the separator period, that
      *> indicates the beginning of a paragraph in the Identification
      *> and Environment Divisions", and §1985:IV.2.1.6: "The separator
      *> period, when used in the formats, has the status of a required
      *> word". The format prints "AUTHOR."; the marked AUTHOR has no
      *> period after it.
      *> A compiler that takes the period of a header as optional
      *> fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5168A.
<<     AUTHOR JOHN SMITH.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "D".
           STOP RUN.
