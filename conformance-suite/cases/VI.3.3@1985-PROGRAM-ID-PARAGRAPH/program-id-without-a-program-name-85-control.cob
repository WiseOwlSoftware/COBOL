      *>--- conformance-case
      *> id: program-id-without-a-program-name-85-control
      *> rules: [1985-GR-VI.3.2-p1, 1985-FMT-VI.3.3.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of
      *> program-id-without-a-program-name-85.
      *> §1985:VI.3.2 p1: "The name of the program must be given in the
      *> first paragraph, which is the PROGRAM-ID paragraph." The
      *> format of §1985:VI.3.3.2 is PROGRAM-ID, a period, program-name,
      *> a period. The name is NONAMEC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NONAMEC.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "DONE".
           STOP RUN.
