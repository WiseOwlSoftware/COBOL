      *>--- conformance-case
      *> id: SR-8_4_6_1-p3-paragraph
      *> rules: [SR-8.4.6.1-p3, 2014-SR-8.4.5-p4, 2002-SR-8.4.5-p4,
      *>    2002-SR-14.8.27.2-11, 2014-SR-14.9.27.2-11,
      *>    SR-14.9.28.3-12]
      *> flag: {kind: syntax, at: {from: 2002}, why: "a procedure-name
      *>    that the program does not declare is found at compile time"}
      *> control: SR-8_4_6_1-p3-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.1 p3, §2014:8.4.5 p4, §2002:8.4.5 p4: a
      *> paragraph-name "may be referenced only by statements in the
      *> source element in which the user-defined word is declared".
      *> P-OUT is a paragraph of the containing program, and the marked
      *> PERFORM of the contained program references it.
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
<<         PERFORM P-OUT.
           EXIT PROGRAM.
       END PROGRAM S1I.
       END PROGRAM S1O.
