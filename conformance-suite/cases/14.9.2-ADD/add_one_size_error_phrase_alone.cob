      *>--- conformance-case
      *> id: add_one_size_error_phrase_alone
      *> rules: [FMT-14.9.2.2, 2014-FMT-14.9.2.1, 2002-FMT-14.8.2.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.2.2: ON SIZE ERROR and NOT ON SIZE ERROR are
      *> alternatives in choice indicators, so either may be written
      *> alone, in each of the three formats of ADD. In each format:
      *>   ON alone, a sum of two digits for the one digit of the
      *>     receiver: the phrase is executed and the receiver keeps
      *>     its value (§2023:14.7.5);
      *>   ON alone, a sum that fits: the phrase is not executed;
      *>   NOT ON alone, a sum that fits: the phrase is executed.
      *> NOT ON alone with a size error is left out: how execution goes
      *> on is then the implementor's (§2023:14.6.13.1.3).
      *> Fails if one phrase needs the other beside it, or if a phrase
      *> alone is executed in the other's case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7S3ADD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S PIC 9 VALUE 5.
       01  T PIC 9 VALUE 3.
       01  G1.
           05  X PIC 9 VALUE 6.
       01  G2.
           05  X PIC 9 VALUE 7.
       01  E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           ADD 9 TO S
               ON SIZE ERROR DISPLAY "F1 SIZE ERROR"
           END-ADD
           MOVE S TO E
           DISPLAY "F1 " E
           ADD 1 TO S
               ON SIZE ERROR DISPLAY "F1 SIZE ERROR AGAIN"
           END-ADD
           MOVE S TO E
           DISPLAY "F1 " E
           ADD 2 TO S
               NOT ON SIZE ERROR DISPLAY "F1 NO SIZE ERROR"
           END-ADD
           MOVE S TO E
           DISPLAY "F1 " E
           ADD S 7 GIVING T
               ON SIZE ERROR DISPLAY "F2 SIZE ERROR"
           END-ADD
           MOVE T TO E
           DISPLAY "F2 " E
           ADD 2 2 GIVING T
               ON SIZE ERROR DISPLAY "F2 SIZE ERROR AGAIN"
           END-ADD
           MOVE T TO E
           DISPLAY "F2 " E
           ADD 3 3 GIVING T
               NOT ON SIZE ERROR DISPLAY "F2 NO SIZE ERROR"
           END-ADD
           MOVE T TO E
           DISPLAY "F2 " E
           ADD CORRESPONDING G1 TO G2
               ON SIZE ERROR DISPLAY "F3 SIZE ERROR"
           END-ADD
           DISPLAY "F3 " G2
           MOVE 1 TO X OF G1
           ADD CORRESPONDING G1 TO G2
               ON SIZE ERROR DISPLAY "F3 SIZE ERROR AGAIN"
           END-ADD
           DISPLAY "F3 " G2
           ADD CORRESPONDING G1 TO G2
               NOT ON SIZE ERROR DISPLAY "F3 NO SIZE ERROR"
           END-ADD
           DISPLAY "F3 " G2
           STOP RUN.
