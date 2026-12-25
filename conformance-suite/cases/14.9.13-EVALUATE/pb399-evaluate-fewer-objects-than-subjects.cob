      *>--- conformance-case
      *> id: pb399-evaluate-fewer-objects-than-subjects
      *> rules: [1985-SR-VI.6.13.3-5, 2002-SR-14.8.12.2-2,
      *>    2014-SR-14.9.12.2-2, SR-14.9.13.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb399-evaluate-fewer-objects-than-subjects-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.13.3 (§2014:14.9.12.2, §2002:14.8.12.2) SR2
      *> (§1985:VI.6.13.3 SR5): the number of selection objects in each
      *> set shall be equal to the number of selection subjects. Two
      *> subjects and one object. The control writes two. Fails if the
      *> marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB399FEW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9 VALUE 1.
       01 WS-B PIC 9 VALUE 9.
       PROCEDURE DIVISION.
       MAIN.
<<         EVALUATE WS-A ALSO WS-B WHEN 1
                   DISPLAY "MATCHED"
               WHEN OTHER
                   DISPLAY "OTHER"
           END-EVALUATE.
           STOP RUN.
