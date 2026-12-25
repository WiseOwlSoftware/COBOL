      *>--- conformance-case
      *> id: suite23-pop-propagate-inside-the-program
      *> rules: [SR-7.3.20.3-2]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: suite23_push_and_pop_of_named_directives
      *> source-format: fixed
      *>---
      *> §2023:7.3.20.3 SR2: "If directive-name is specified, the POP
      *> directive shall not be specified where directive-name must not
      *> be specified." PROPAGATE must not stand within a compilation
      *> unit (§2023:7.3.21.3 SR1).
      *> The state that the marked line names is saved, so the line
      *> breaks no other rule (§2023:7.3.20.4 GR2).
      *> Fails if the marked line is accepted in silence.
       >>PUSH PROPAGATE
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23PPN.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "A"
       >>PUSH LISTING
<<     >>POP PROPAGATE
           DISPLAY "B"
           STOP RUN.
