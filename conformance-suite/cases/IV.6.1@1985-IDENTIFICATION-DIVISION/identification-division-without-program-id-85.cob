      *>--- conformance-case
      *> id: identification-division-without-program-id-85
      *> rules: [1985-SR-IV.6.1.2-p1, 1985-GR-VI.3.2-p1]
      *> flag: {kind: syntax, at: [85], why: "the paragraph is absent
      *>    from the source text"}
      *> control: identification-division-without-program-id-85-control
      *> source-format: fixed
      *>---
      *> §1985:IV.6.1.2: "The name of the program must be given in the
      *> first paragraph, which is the PROGRAM-ID paragraph. The other
      *> paragraphs are optional". This Identification Division has no
      *> paragraph.
      *> A compiler that gives the program a name of its own, such as
      *> that of the source file, fails.
       IDENTIFICATION DIVISION.
<<     DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY A.
           STOP RUN.
