      *>--- conformance-case
      *> id: g2rnd04_random_integer_seed_control
      *> rules: [2002-AR-15.62.2-2, 2014-AR-15.70.2-2, AR-15.75.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2rnd04-random-noninteger-seed: the seed is an
      *> integer data item, which §2023:15.75.3 AR2 (§2014:15.70.2 AR2,
      *> §2002:15.62.2 AR2) takes, and a random number is less than 1
      *> (§2023:15.75.4 RV1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RND04.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-FR    PIC 99 VALUE 25.
       01  R       PIC 9V9(9).
       PROCEDURE DIVISION.
       P-MAIN.
           COMPUTE R = FUNCTION RANDOM(W-FR)
           IF R < 1
               DISPLAY "BELOW 1"
           ELSE
               DISPLAY "NOT BELOW 1"
           END-IF
           STOP RUN.
