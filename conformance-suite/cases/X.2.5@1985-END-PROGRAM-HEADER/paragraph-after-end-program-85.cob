      *>--- conformance-case
      *> id: paragraph-after-end-program-85
      *> rules: [1985-GR-X.2.5.4-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85], why: "what follows the end
      *>    program header is found in the source text alone"}
      *> control: paragraph-after-end-program-85-control
      *>---
      *> §1985:X.2.5.4 GR4: "if the next source statement is a COBOL
      *> statement, it must be the Identification Division header of a
      *> program to be compiled separately"
      *> A paragraph follows the end program header of a program that no
      *> other contains.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EPNXS.
       PROCEDURE DIVISION.
       P-1.
           DISPLAY "ONLY".
           STOP RUN.
       END PROGRAM EPNXS.
<<     P-2. DISPLAY "LATE".
