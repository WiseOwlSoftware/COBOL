      *>--- conformance-case
      *> id: all_literal_sized_by_a_boolean_expression_in_each_use
      *> rules: [2002-GR-8.3.1.2.5.3-2, 2014-GR-8.3.1.2.5.3-2,
      *>    GR-8.3.3.6.4-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.3.3.6.4 GR2 (§2002:8.3.1.2.5.3 GR2, §2014:8.3.1.2.5.3
      *> GR2): in association with an intermediate result the string of
      *> an ALL literal "is repeated character by character" until it
      *> has the size of the result.
      *> The intermediate results here: A B-OR B is 111111, A B-AND B is
      *> 000000, E (n) B-OR A is 110000, 110101 and 111111 for n = 1 to
      *> 3, and A (1:2) B-OR L is 11, a result of two positions.
      *> Each line is one place that pairs the constant with a result:
      *> 1 the constant on the left, 2 NOT =, 3 an abbreviated relation
      *> (111111 = 001111 is false, 111111 = 111111 is true), 4 the
      *> constant ZERO, 5 a selection object (101010 is not the subject,
      *> 111111 is), 6 a selection subject, 7 UNTIL (true at the first
      *> test, so N stays 0), 8 WHEN of SEARCH (the third element is the
      *> first that is all ones), 9 a result of two positions.
      *> A constant that kept its one position would be extended with
      *> boolean zeros; every line but 4 would then differ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7CALLEX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 1(6) VALUE B"110000".
       01 B PIC 1(6) VALUE B"001111".
       01 C PIC 1(6) VALUE B"010101".
       01 L PIC 1 VALUE B"1".
       01 N PIC 9 VALUE 0.
       01 NX PIC X.
       01 T.
          05 E PIC 1(6) OCCURS 3 INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-P.
           IF ALL B"1" = A B-OR B
               DISPLAY "1 TRUE"
           ELSE
               DISPLAY "1 FALSE"
           END-IF
           IF A B-OR B NOT = ALL B"1"
               DISPLAY "2 TRUE"
           ELSE
               DISPLAY "2 FALSE"
           END-IF
           IF A B-OR B = B OR ALL B"1"
               DISPLAY "3 TRUE"
           ELSE
               DISPLAY "3 FALSE"
           END-IF
           IF A B-AND B = ZERO
               DISPLAY "4 TRUE"
           ELSE
               DISPLAY "4 FALSE"
           END-IF
           EVALUATE A B-OR B
               WHEN ALL B"10"
                   DISPLAY "5 ALL 10"
               WHEN ALL B"1"
                   DISPLAY "5 ALL 1"
               WHEN OTHER
                   DISPLAY "5 OTHER"
           END-EVALUATE
           EVALUATE ALL B"1"
               WHEN A B-AND B
                   DISPLAY "6 AND"
               WHEN A B-OR B
                   DISPLAY "6 OR"
               WHEN OTHER
                   DISPLAY "6 OTHER"
           END-EVALUATE
           PERFORM UNTIL A B-OR B = ALL B"1" OR N > 3
               ADD 1 TO N
           END-PERFORM
           MOVE N TO NX
           DISPLAY "7 " NX
           MOVE A TO E (1)
           MOVE C TO E (2)
           MOVE B TO E (3)
           SET IX TO 1
           SEARCH E
               AT END
                   DISPLAY "8 NONE"
               WHEN E (IX) B-OR A = ALL B"1"
                   SET N TO IX
                   MOVE N TO NX
                   DISPLAY "8 " NX
           END-SEARCH
           IF A (1:2) B-OR L = ALL B"1"
               DISPLAY "9 TRUE"
           ELSE
               DISPLAY "9 FALSE"
           END-IF
           STOP RUN.
