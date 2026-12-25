      *>--- conformance-case
      *> id: evaluate-directive-in-two-library-texts
      *> rules: [SR-7.3.13.3-9, 2014-SR-7.3.10.2-9,
      *>    2002-SR-7.2.10.2-9]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_evaluate_all_in_library_text
      *> files: [W14EVB.cpy, P3BEVE.cpy]
      *> source-format: fixed
      *>---
      *> §2014:7.3.10.2 SR9 (§2002:7.2.10.2, §2023:7.3.13.3): "The
      *> phrases of a given EVALUATE directive shall be specified all
      *> in the same library text or all in source-text." The first
      *> library text has the EVALUATE and WHEN phrases, and the marked
      *> line of the second one has the END-EVALUATE phrase.
      *> Fails if the marked line is accepted in silence, as by a
      *> compiler that asks only whether each phrase stands in some
      *> library text, or that compares the nesting of the COPY
      *> statements.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVTWOLIB.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY W14EVB.
           COPY P3BEVE.
           DISPLAY "END"
           STOP RUN.
