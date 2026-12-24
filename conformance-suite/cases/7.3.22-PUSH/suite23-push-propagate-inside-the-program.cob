      *>--- conformance-case
      *> id: suite23-push-propagate-inside-the-program
      *> rules: [SR-7.3.22.3-2]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: suite23_push_and_pop_of_named_directives
      *> source-format: fixed
      *>---
      *> §2023:7.3.22.3 SR2: "If directive-name is specified, the PUSH
      *> directive shall not be specified where directive-name must not
      *> be specified." PROPAGATE must not stand within a compilation
      *> unit (§2023:7.3.21.3 SR1).
      *> Fails if the marked line is accepted in silence.
       >>PUSH PROPAGATE
       >>POP PROPAGATE
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23PPN.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "A"
<<     >>PUSH PROPAGATE
       >>POP LISTING
           DISPLAY "B"
           STOP RUN.
