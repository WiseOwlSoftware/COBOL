      *>--- conformance-case
      *> id: evaluate-opened-and-closed-in-two-library-texts
      *> rules: [SR-7.3.13.3-9, 2014-SR-7.3.10.2-9, 2002-SR-7.2.10.2-9]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_evaluate_all_in_library_text
      *> files: [W14EVB.cpy, P3BEVE.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.3.13.3 SR9 (§2014:7.3.10.2, §2002:7.2.10.2): without
      *> text-1 and text-2 the phrases of an EVALUATE directive "shall
      *> all be specified in the same library text or all in
      *> source-text". The directive begins in one library text, and
      *> the marked line of another ends it.
      *> Fails if the marked line is accepted in silence: a compiler
      *> that asks only whether each phrase stands in library text.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVTWOLIB.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY W14EVB.
           COPY P3BEVE.
           DISPLAY "END"
           STOP RUN.
