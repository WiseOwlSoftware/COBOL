      *>--- conformance-case
      *> id: paragraph-after-contained-end-program-85
      *> rules: [1985-GR-X.2.5.4-3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85], why: "what follows the end
      *>    program header is found in the source text alone"}
      *> control: paragraph-after-contained-end-program-85-control
      *>---
      *> §1985:X.2.5.4 GR3: "the next statement must either be an
      *> Identification Division header or another end program header
      *> which terminates the containing program"
      *> A paragraph follows the end program header of the contained
      *> program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EPNXO.
       PROCEDURE DIVISION.
       P-1.
           CALL "EPNXI".
           DISPLAY "OUTER".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EPNXI.
       PROCEDURE DIVISION.
       I-1.
           DISPLAY "INNER".
           EXIT PROGRAM.
       END PROGRAM EPNXI.
<<     P-2. DISPLAY "LATE".
       END PROGRAM EPNXO.
