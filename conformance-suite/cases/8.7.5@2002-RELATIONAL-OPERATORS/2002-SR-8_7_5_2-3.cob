      *>--- conformance-case
      *> id: 2002-SR-8_7_5_2-3
      *> rules: [2002-SR-8.7.5.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.7.5.2 SR3 (Relational operators). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WEAK:
      *> Format 2 specifies extended relational operators (>=, <=,
      *> GREATER THAN OR EQUAL TO, LESS THAN OR EQUAL TO); the test uses
      *> only Format 1 operators (= and NOT EQUAL TO); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELOPS2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC 9 VALUE 5.
       01  Y PIC 9 VALUE 5.
       01  Z PIC 9 VALUE 3.
       PROCEDURE DIVISION.
           IF X >= Y
               DISPLAY "GE EQUAL TRUE"
           ELSE
               DISPLAY "GE EQUAL FALSE"
           END-IF
           IF Z >= X
               DISPLAY "GE LESS TRUE"
           ELSE
               DISPLAY "GE LESS FALSE"
           END-IF
           IF X IS GREATER THAN OR EQUAL TO Z
               DISPLAY "GE WORDS TRUE"
           ELSE
               DISPLAY "GE WORDS FALSE"
           END-IF
           IF X <= Y
               DISPLAY "LE EQUAL TRUE"
           ELSE
               DISPLAY "LE EQUAL FALSE"
           END-IF
           IF X <= Z
               DISPLAY "LE GREATER TRUE"
           ELSE
               DISPLAY "LE GREATER FALSE"
           END-IF
           IF Y IS LESS THAN OR EQUAL TO X
               DISPLAY "LE WORDS TRUE"
           ELSE
               DISPLAY "LE WORDS FALSE"
           END-IF
           STOP RUN.
