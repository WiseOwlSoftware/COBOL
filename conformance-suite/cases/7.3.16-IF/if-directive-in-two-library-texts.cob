      *>--- conformance-case
      *> id: if-directive-in-two-library-texts
      *> rules: [SR-7.3.16.3-7, 2014-SR-7.3.14.2-7, 2002-SR-7.2.13.2-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-7_2_13_2-7
      *> files: [PB1363IF.cpy, P3BIFX.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.3.16.3 SR7 (§2014:7.3.14.2, §2002:7.2.13.2): "The
      *> phrases of a given IF directive shall be specified all in the
      *> same library text or all in source-text." One library text has
      *> the IF phrase, and the marked line of another has the END-IF
      *> phrase. In the control one library text has a whole directive.
      *> Fails if the marked line is accepted in silence: a compiler
      *> that asks only whether each phrase stands in library text.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M103IF2.
       PROCEDURE DIVISION.
       >>DEFINE V AS 1
       MAIN-P.
           COPY PB1363IF.
           COPY P3BIFX.
           STOP RUN.
