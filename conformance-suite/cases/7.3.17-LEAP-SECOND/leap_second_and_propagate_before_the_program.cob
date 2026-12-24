      *>--- conformance-case
      *> id: leap_second_and_propagate_before_the_program
      *> rules: [SR-7.3.17.3-1, SR-7.3.21.3-1, 2014-SR-7.3.15.2-1,
      *>    2002-SR-7.2.14.2-1, 2014-SR-7.3.18.2-1, 2002-SR-7.2.17.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.3.17.3 SR1 and §2023:7.3.21.3 SR1 (the same in 2014 and
      *> 2002): the two directives stand outside the compilation unit.
      *> The control of leap-second-inside-the-program,
      *> propagate-inside-the-program.
       >>LEAP-SECOND OFF
       >>PROPAGATE OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTSIDE.
       PROCEDURE DIVISION.
           DISPLAY "DONE"
           STOP RUN.
