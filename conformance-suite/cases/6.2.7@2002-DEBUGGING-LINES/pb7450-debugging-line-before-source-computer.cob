      *>--- conformance-case
      *> id: pb7450-debugging-line-before-source-computer
      *> rules: [2002-SR-6.2.7-p2]
      *> flag: {kind: syntax, at: [2002]}
      *> control: debugging-line-after-source-computer-control
      *> source-format: fixed
      *>---
      *> §2002:6.2.7: "A debugging line is permitted anywhere in a
      *> compilation unit after the SOURCE-COMPUTER paragraph." The
      *> marked debugging line stands before that paragraph. What it
      *> holds is a paragraph in its place, so that nothing else is
      *> wrong.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7450A.
<<    D OPTIONS. ARITHMETIC IS NATIVE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       PROCEDURE DIVISION.
           DISPLAY "MAIN".
           STOP RUN.
