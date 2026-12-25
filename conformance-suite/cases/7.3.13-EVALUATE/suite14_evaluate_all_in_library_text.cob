      *>--- conformance-case
      *> id: suite14_evaluate_all_in_library_text
      *> rules: [SR-7.3.13.3-9, 2014-SR-7.3.10.2-9, 2002-SR-7.2.10.2-9,
      *>    SR-7.3.3-8, 2014-SR-7.3.2-8, 2002-SR-7.2.2-8]
      *> accept: {from: 2002}
      *> files: [W14EVA.cpy]
      *> source-format: fixed
      *>---
      *> §2014:7.3.10.2 SR9: "The phrases of a given EVALUATE directive
      *> shall be specified all in the same library text or all in
      *> source-text."
      *> The EVALUATE directive and all its phrases are in one library
      *> text. The control of the case in which the last phrase is in
      *> the source text.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WHSWWZD.
       PROCEDURE DIVISION.
       MAIN-P.
           COPY W14EVA.
           DISPLAY "END"
           STOP RUN.
