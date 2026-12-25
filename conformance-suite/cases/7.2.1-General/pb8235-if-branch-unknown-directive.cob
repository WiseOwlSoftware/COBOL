      *>--- conformance-case
      *> id: pb8235-if-branch-unknown-directive
      *> rules: [SR-7.2.1-p2, 2014-SR-7.2-p2, 2002-SR-7.1-p2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: false_path_correct_directive
      *> source-format: fixed
      *>---
      *> §2023:7.2.1 (§2014:7.2, §2002:7.1): compiler directives are
      *> among the elements that "shall be syntactically correct in the
      *> initial source text and library text", and text-1 of an IF
      *> directive whose condition is false is initial source text.
      *> WIBBLE on the marked line is no compiler-directive word
      *> (§2023:8.12, §2014:8.12, §2002:8.12), so the line is no correct
      *> directive.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8235A.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF 1 = 2
<<     >>WIBBLE
       >>END-IF
           DISPLAY "OK".
           STOP RUN.
