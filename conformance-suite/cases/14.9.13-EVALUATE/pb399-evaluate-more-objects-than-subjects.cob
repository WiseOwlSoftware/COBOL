      *>--- conformance-case
      *> id: pb399-evaluate-more-objects-than-subjects
      *> rules: [1985-SR-VI.6.13.3-5, 2002-SR-14.8.12.2-2,
      *>    2014-SR-14.9.12.2-2, SR-14.9.13.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb399-evaluate-more-objects-than-subjects-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.13.3 (§2014:14.9.12.2, §2002:14.8.12.2) SR2
      *> (§1985:VI.6.13.3 SR5): the number of selection objects in each
      *> set shall be equal to the number of selection subjects. One
      *> subject and two objects. The control writes one. Fails if the
      *> marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB399MORE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN.
<<         EVALUATE WS-A WHEN 1 ALSO 2
                   DISPLAY "MATCHED"
               WHEN OTHER
                   DISPLAY "OTHER"
           END-EVALUATE.
           STOP RUN.
