      *>--- conformance-case
      *> id: program-id-without-a-program-name-85
      *> rules: [1985-GR-VI.3.2-p1, 1985-FMT-VI.3.3.2,
      *>    1985-SR-IV.6.1.2-p1]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the paragraph is in the text and gives no name"}
      *> control: program-id-without-a-program-name-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.3.2 p1: "The name of the program must be given in the
      *> first paragraph, which is the PROGRAM-ID paragraph." The
      *> format of §1985:VI.3.3.2 is PROGRAM-ID, a period, program-name,
      *> a period. The marked paragraph has both periods and no
      *> name. A compiler that supplies a name of its own, such as that
      *> of the source file, accepts it.
       IDENTIFICATION DIVISION.
<<     PROGRAM-ID. .
       PROCEDURE DIVISION.
       P1.
           DISPLAY "DONE".
           STOP RUN.
