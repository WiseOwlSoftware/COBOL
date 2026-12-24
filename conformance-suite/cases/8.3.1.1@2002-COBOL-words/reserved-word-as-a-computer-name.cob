      *>--- conformance-case
      *> id: reserved-word-as-a-computer-name
      *> rules: [2002-SR-8.3.1.1.3-p1, 2002-SR-8.3.1.1-1,
      *>    2014-SR-8.3.1.1.3-p1, 2014-SR-8.3.1.1-1,
      *>    SR-8.3.2.4.1-p1, SR-8.3.2.1-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: computer_name_that_is_no_reserved_word
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.3 p1, §2014:8.3.1.1.3 p1, §2023:8.3.2.4.1 p1:
      *> "Reserved words shall not be used as system-names or
      *> user-defined words."
      *> A computer-name is a system-name (§2002:8.3.1.1.2,
      *> §2014:8.3.1.1.2, §2023:8.3.2.3.1). ADD is reserved at every
      *> edition (§2002:8.9, §2014:8.9, §2023:8.9), and the marked
      *> paragraph has it in the place of the computer-name.
      *> Fails if a reserved word is taken as a system-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSVSYSF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
<<     SOURCE-COMPUTER. ADD.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
