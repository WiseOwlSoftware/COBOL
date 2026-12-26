      *>--- conformance-case
      *> id: r85-replace-off-without-period
      *> rules: [1985-SR-XII.3.3-2, 2002-FMT-7.1.3.1,
      *>    2014-FMT-7.2.3.1, FMT-7.2.4.2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: r85-replace-off-without-period-control
      *> source-format: fixed
      *>---
      *> §1985:XII.3.3 SR2: "A REPLACE statement must be terminated by a
      *> separator period." No separator period follows OFF; the period
      *> of the line ends the DISPLAY statement.
      *> Fails if the marked line is accepted in silence.
      *> The general format ends with the period from 2002 on too
      *> (§2002:7.1.3.1, §2014:7.2.3.1, §2023:7.2.4.2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85OFWF.
       PROCEDURE DIVISION.
       MAIN-P.
<<         REPLACE OFF DISPLAY "DONE".
           STOP RUN.
