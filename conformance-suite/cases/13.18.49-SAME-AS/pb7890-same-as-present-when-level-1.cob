      *>--- conformance-case
      *> id: pb7890-same-as-present-when-level-1
      *> rules: [GR-13.18.49.4-1, 2002-GR-13.16.47.3-1,
      *>    2014-GR-13.18.49.3-1, SR-13.16.3-20,
      *>    2002-SR-13.14.2-18, 2014-SR-13.16.2-20]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7890.
      *> B may have a PRESENT WHEN clause at level 5. A SAME AS B has
      *> it too (§2023:13.18.49.4 GR1), at level 1, where §2023:13.16.3
      *> SR20 forbids it: "The PRESENT WHEN clause shall not be
      *> specified in a data description entry that has a level number
      *> of 1 or 77."
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7890I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 0.
       01 A SAME AS B.
       01 G.
          05 B PIC 9(2) PRESENT WHEN K = 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
