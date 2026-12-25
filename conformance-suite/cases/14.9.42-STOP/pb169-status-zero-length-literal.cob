      *>--- conformance-case
      *> id: pb169-status-zero-length-literal
      *> rules: [SR-14.9.42.3-4, 2014-SR-14.9.38.2-4]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: pb169-status-zero-length-literal-control
      *> source-format: fixed
      *>---
      *> ISO 14.9.42.3 syntax rule 4: "Literal-1 shall not be a zero-length
      *> literal." Unenforced at both verbs before kb/Work PB169 - the operand
      *> went through the ARITHMETIC funnel, whose rule (8.8.1.1) does not
      *> govern this position at all, so the position's own three rules were
      *> never asked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB169N1.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "DONE".
<<         STOP RUN WITH NORMAL STATUS "".
