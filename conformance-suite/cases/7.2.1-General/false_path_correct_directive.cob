      *>--- conformance-case
      *> id: false_path_correct_directive
      *> rules: [SR-7.2.1-p2, 2014-SR-7.2-p2, 2002-SR-7.1-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.2.1 (§2014:7.2, §2002:7.1): compiler directives are
      *> among the elements that "shall be syntactically correct in the
      *> initial source text and library text", and text-1 of an IF
      *> directive whose condition is false is initial source text. The
      *> PAGE directive there is correct, and it is omitted.
      *> The control of pb8235-if-branch-unknown-directive.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8235A.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF 1 = 2
       >>PAGE
       >>END-IF
           DISPLAY "OK".
           STOP RUN.
