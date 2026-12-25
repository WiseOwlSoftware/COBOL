      *>--- conformance-case
      *> id: g2rnd04-random-noninteger-seed
      *> rules: [2002-AR-15.62.2-2, 2014-AR-15.70.2-2, AR-15.75.3-2]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "The argument rule states the type of an argument, and
      *>    the syntax rule on argument-1 of a function-identifier
      *>    (§2023:8.4.3.2.3 SR8) sends to it"}
      *> control: g2rnd04_random_integer_seed_control
      *> source-format: fixed
      *>---
      *> §2023:15.75.3 AR2, §2014:15.70.2 AR2, §2002:15.62.2 AR2: "If
      *> argument-1 is specified, it shall be zero or a positive
      *> integer." The table of functions types the argument Int1, and
      *> an integer argument is "An arithmetic expression that will
      *> always result in an integer value or an integer data item"
      *> (§2002:15.2 AR5). W-FR PIC 9V9 is no integer data item, so the
      *> reference is flagged (the run-time half, a negative integer,
      *> is the test g2rnd02-random-seed-class-and-domain).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RND04.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-FR    PIC 9V9 VALUE 2.5.
       01  R       PIC 9V9(9).
       PROCEDURE DIVISION.
       P-MAIN.
<<         COMPUTE R = FUNCTION RANDOM(W-FR)
           IF R < 1
               DISPLAY "BELOW 1"
           ELSE
               DISPLAY "NOT BELOW 1"
           END-IF
           STOP RUN.
