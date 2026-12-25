      *>--- conformance-case
      *> id: abbreviated_relation_operators_in_words
      *> rules: [2002-FMT-8.8.4.2.4.1, 2014-FMT-8.8.4.2.4.1,
      *>    FMT-8.8.4.12.2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.12.2 (§2002:8.8.4.2.4.1, §2014:8.8.4.2.4.1): the
      *> abbreviated relation takes a simple or an extended relational
      *> operator, here in words, with the optional words IS, THAN and
      *> TO and without them. A is 2. W1: 2 > 5 or 2 < 3, true; with
      *> the first operator kept it is false. W2: 2 = 2 and 2 not < 1,
      *> true; without NOT, or with the first operator kept, false.
      *> W3: 2 < 1 or 2 >= 2, true; with GREATER alone false. W4: 2 >
      *> 1 and 2 <= 1, false; with the first operator kept true. Fails
      *> if only an operator symbol may follow AND or OR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ABBRWORD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF A IS GREATER THAN 5 OR IS LESS THAN 3
               DISPLAY "W1 TRUE"
           ELSE
               DISPLAY "W1 FALSE"
           END-IF
           IF A EQUAL TO 2 AND IS NOT LESS THAN 1
               DISPLAY "W2 TRUE"
           ELSE
               DISPLAY "W2 FALSE"
           END-IF
           IF A LESS 1 OR GREATER OR EQUAL 2
               DISPLAY "W3 TRUE"
           ELSE
               DISPLAY "W3 FALSE"
           END-IF
           IF A GREATER 1 AND IS LESS THAN OR EQUAL TO 1
               DISPLAY "W4 TRUE"
           ELSE
               DISPLAY "W4 FALSE"
           END-IF
           STOP RUN.
