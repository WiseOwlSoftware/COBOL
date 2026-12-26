      *>--- conformance-case
      *> id: divide_one_size_error_phrase_alone
      *> rules: [FMT-14.9.12.2, 2014-FMT-14.9.11.1, 2002-FMT-14.8.11.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.12.2: ON SIZE ERROR and NOT ON SIZE ERROR are
      *> alternatives in choice indicators, so either may be written
      *> alone, in each of the five formats of DIVIDE. In each format:
      *>   ON alone, a division by zero (F1) or a quotient of two digits
      *>     for the one digit of the receiver: the phrase is executed,
      *>     and the receiver and the remainder keep their values
      *>     (§2023:14.7.5, §2023:14.9.12.4 GR6);
      *>   ON alone, a quotient that fits: the phrase is not executed;
      *>   NOT ON alone, a quotient that fits: the phrase is executed.
      *> NOT ON alone with a size error is left out: how execution goes
      *> on is then the implementor's (§2023:14.6.13.1.3).
      *> Fails if one phrase needs the other beside it, or if a phrase
      *> alone is executed in the other's case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7M19DIV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T PIC 9 VALUE 8.
       01  R PIC 9 VALUE 0.
       01  E PIC X.
       01  E2 PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DIVIDE 0 INTO T
               ON SIZE ERROR DISPLAY "F1 SIZE ERROR"
           END-DIVIDE
           MOVE T TO E
           DISPLAY "F1 " E
           DIVIDE 2 INTO T
               ON SIZE ERROR DISPLAY "F1 SIZE ERROR AGAIN"
           END-DIVIDE
           MOVE T TO E
           DISPLAY "F1 " E
           DIVIDE 4 INTO T
               NOT ON SIZE ERROR DISPLAY "F1 NO SIZE ERROR"
           END-DIVIDE
           MOVE T TO E
           DISPLAY "F1 " E
           DIVIDE 2 INTO 90 GIVING T
               ON SIZE ERROR DISPLAY "F2 SIZE ERROR"
           END-DIVIDE
           MOVE T TO E
           DISPLAY "F2 " E
           DIVIDE 2 INTO 14 GIVING T
               ON SIZE ERROR DISPLAY "F2 SIZE ERROR AGAIN"
           END-DIVIDE
           MOVE T TO E
           DISPLAY "F2 " E
           DIVIDE 2 INTO 12 GIVING T
               NOT ON SIZE ERROR DISPLAY "F2 NO SIZE ERROR"
           END-DIVIDE
           MOVE T TO E
           DISPLAY "F2 " E
           DIVIDE 90 BY 2 GIVING T
               ON SIZE ERROR DISPLAY "F3 SIZE ERROR"
           END-DIVIDE
           MOVE T TO E
           DISPLAY "F3 " E
           DIVIDE 16 BY 2 GIVING T
               ON SIZE ERROR DISPLAY "F3 SIZE ERROR AGAIN"
           END-DIVIDE
           MOVE T TO E
           DISPLAY "F3 " E
           DIVIDE 10 BY 2 GIVING T
               NOT ON SIZE ERROR DISPLAY "F3 NO SIZE ERROR"
           END-DIVIDE
           MOVE T TO E
           DISPLAY "F3 " E
           DIVIDE 2 INTO 91 GIVING T
               REMAINDER R
               ON SIZE ERROR DISPLAY "F4 SIZE ERROR"
           END-DIVIDE
           MOVE T TO E
           MOVE R TO E2
           DISPLAY "F4 " E " " E2
           DIVIDE 2 INTO 9 GIVING T
               REMAINDER R
               ON SIZE ERROR DISPLAY "F4 SIZE ERROR AGAIN"
           END-DIVIDE
           MOVE T TO E
           MOVE R TO E2
           DISPLAY "F4 " E " " E2
           DIVIDE 3 INTO 8 GIVING T
               REMAINDER R
               NOT ON SIZE ERROR DISPLAY "F4 NO SIZE ERROR"
           END-DIVIDE
           MOVE T TO E
           MOVE R TO E2
           DISPLAY "F4 " E " " E2
           DIVIDE 91 BY 2 GIVING T
               REMAINDER R
               ON SIZE ERROR DISPLAY "F5 SIZE ERROR"
           END-DIVIDE
           MOVE T TO E
           MOVE R TO E2
           DISPLAY "F5 " E " " E2
           DIVIDE 31 BY 4 GIVING T
               REMAINDER R
               ON SIZE ERROR DISPLAY "F5 SIZE ERROR AGAIN"
           END-DIVIDE
           MOVE T TO E
           MOVE R TO E2
           DISPLAY "F5 " E " " E2
           DIVIDE 49 BY 5 GIVING T
               REMAINDER R
               NOT ON SIZE ERROR DISPLAY "F5 NO SIZE ERROR"
           END-DIVIDE
           MOVE T TO E
           MOVE R TO E2
           DISPLAY "F5 " E " " E2
           STOP RUN.
