      *>--- conformance-case
      *> id: 1985-GR-VI_3_2-p1-first-85
      *> rules: [1985-GR-VI.3.2-p1]
      *> flag: {kind: syntax, at: [85], why: "the order of the
      *>    paragraphs is read in the text"}
      *> control: 1985-GR-VI_3_2-p1-control-85
      *> source-format: fixed
      *>---
      *> §1985:VI.3.2 p1: "The name of the program must be given in the
      *> first paragraph, which is the PROGRAM-ID paragraph." The first
      *> paragraph is the marked one, AUTHOR.
       IDENTIFICATION DIVISION.
<<     AUTHOR. A PROGRAMMER.
       PROGRAM-ID. IDCTL.
       SECURITY. NONE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "IDENTIFIED".
           STOP RUN.
