      *>--- conformance-case
      *> id: 2014-GR-14_4_2-p1
      *> rules: [2014-GR-14.4.2-p1, 2002-GR-14.3.2-p1, GR-14.4.3-p1]
      *> flag: {kind: syntax, at: {from: 2002}, why: "no program text
      *>    has a paragraph-name without its separator period"}
      *> control: 2014-GR-14_4_2-p1-control
      *> source-format: fixed
      *>---
      *> §2014:14.4.2 (§2002:14.3.2, §2023:14.4.3): "A paragraph
      *> consists of a paragraph-name followed by a separator period
      *> and by zero, one, or more successive sentences".
      *> N-P stands where a paragraph-name stands and no separator
      *> period follows it. A compiler that takes a word at the
      *> beginning of the line for a paragraph-name without the period
      *> accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PNNP.
       PROCEDURE DIVISION.
       M-P.
           DISPLAY "M".
<<     N-P DISPLAY "N".
           STOP RUN.
