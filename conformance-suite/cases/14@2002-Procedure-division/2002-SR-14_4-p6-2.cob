      *>--- conformance-case
      *> id: 2002-SR-14_4-p6-2
      *> rules: [2002-SR-14.4-p6, 2014-SR-14.5-p6, SR-14.5.1-p6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-14_4-p6-2-control
      *> source-format: fixed
      *>---
      *> §2002:14.4 (§2014:14.5, §2023:14.5.1): "A sentence is a
      *> sequence of one or more procedural statements, the last of
      *> which is terminated by a separator period."
      *> No separator period ends STOP RUN, the last statement of the
      *> last sentence: the end marker follows it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOPERIOD.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "A".
           DISPLAY "B"
<<         STOP RUN END PROGRAM NOPERIOD.
