      *>--- conformance-case
      *> id: program-attributes-without-an-option-85
      *> rules: [1985-SR-IV.2.1.4-p3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: program-attributes-without-an-option-85-control
      *>---
      *> §1985:IV.2.1.4 p3: "one or more of the unique options
      *> contained within the choice indicators must be specified". The
      *> PROGRAM-ID paragraph encloses COMMON and INITIAL in choice
      *> indicators, and the marked line writes IS and PROGRAM with
      *> neither of them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ATTNON.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "ATTNONA".
           STOP RUN.
       IDENTIFICATION DIVISION.
<<     PROGRAM-ID. ATTNONA IS PROGRAM.
       PROCEDURE DIVISION.
       SUB-PARA.
           DISPLAY "SUB".
           EXIT PROGRAM.
       END PROGRAM ATTNONA.
       END PROGRAM ATTNON.
