      *>--- conformance-case
      *> id: SR-8_4_6_1-p3
      *> rules: [SR-8.4.6.1-p3, 2014-SR-8.4.5-p4, 2002-SR-8.4.5-p4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: SR-8_4_6_1-p3-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.1: a section-name is referenced only in its own source
      *> element.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S1O.
       PROCEDURE DIVISION.
       M-S SECTION.
       M.
           CALL "S1I".
           STOP RUN.
       S-OUT SECTION.
       P-OUT.
           CONTINUE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S1I.
       PROCEDURE DIVISION.
       M-S SECTION.
       M.
<<         PERFORM S-OUT.
           EXIT PROGRAM.
       END PROGRAM S1I.
       END PROGRAM S1O.
