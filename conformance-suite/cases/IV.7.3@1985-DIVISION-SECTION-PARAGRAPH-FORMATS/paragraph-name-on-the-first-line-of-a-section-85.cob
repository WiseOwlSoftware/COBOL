      *>--- conformance-case
      *> id: paragraph-name-on-the-first-line-of-a-section-85
      *> rules: [1985-SR-IV.7.3.3-p2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: paragraph-name-on-the-first-line-of-a-section-85-control
      *>---
      *> §1985:IV.7.3.3 p2: "The paragraph header or paragraph-name
      *> starts in area A of any line following the first line of a
      *> division or a section." The marked line is the first line of
      *> the section S1, and the paragraph-name P1 stands in it, behind
      *> the section header, which starts in area A as it must.
      *> Fails in a compiler that looks only at the first word of a
      *> line for its area.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PARSECL.
       PROCEDURE DIVISION.
       S0 SECTION.
       P0.
           DISPLAY "X".
<<     S1 SECTION. P1.
           DISPLAY "Y".
           STOP RUN.
