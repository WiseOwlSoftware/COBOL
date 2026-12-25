      *>--- conformance-case
      *> id: paragraph-name-on-the-first-line-of-a-division-85
      *> rules: [1985-SR-IV.7.3.3-p2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: paragraph-name-on-the-first-line-of-a-division-85-control
      *>---
      *> §1985:IV.7.3.3 p2: "The paragraph header or paragraph-name
      *> starts in area A of any line following the first line of a
      *> division or a section." The marked line is the first line of
      *> the Procedure Division, and the paragraph-name P1 stands in it,
      *> behind the division header, which starts in area A as it must.
      *> Fails in a compiler that applies the rule to the first line of
      *> a section only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PARDIVL.
<<     PROCEDURE DIVISION. P1.
           DISPLAY "Y".
           STOP RUN.
