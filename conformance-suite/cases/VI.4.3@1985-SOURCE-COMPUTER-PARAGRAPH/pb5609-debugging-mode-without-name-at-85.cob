      *>--- conformance-case
      *> id: pb5609-debugging-mode-without-name-at-85
      *> rules: [1985-FMT-VI.4.3.2, 1985-FMT-XV.2.1.2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5609-debugging-mode-without-name-at-85-control
      *>---
      *> kb/Work PB5609 - the edition half of
      *> pb5609_debugging_mode_without_name. §1985:VI.4.3.2 (and
      *> §1985:XV.2.1.2, the same format) prints
      *>   SOURCE-COMPUTER. [ computer-name [ WITH DEBUGGING MODE ] . ]
      *> the clause inside the bracket that holds the required name, so
      *> the clause without a name is not a form of 1985; §2002:12.2.4.1
      *> gives the clause a bracket of its own. The marked line has the
      *> clause and no computer-name.
      *> Fails if the paragraph of 2002, whose computer-name is
      *> optional, is taken at 85 too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5609R8.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
<<     SOURCE-COMPUTER. WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
