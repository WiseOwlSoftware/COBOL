      *>--- conformance-case
      *> id: condition_element_pairs_control
      *> rules: [SR-8.8.4.11.3-T5.1, SR-8.8.4.11.3-T5.2,
      *>    SR-8.8.4.11.3-T5.3, SR-8.8.4.11.3-T5.4,
      *>    SR-8.8.4.11.3-T5.5, 1985-SR-VI.6.3.2.3-T1.1,
      *>    1985-SR-VI.6.3.2.3-T1.2, 1985-SR-VI.6.3.2.3-T1.3,
      *>    1985-SR-VI.6.3.2.3-T1.4, 1985-SR-VI.6.3.2.3-T1.5,
      *>    2002-SR-8.8.4.2.3-T6.1, 2002-SR-8.8.4.2.3-T6.2,
      *>    2002-SR-8.8.4.2.3-T6.3, 2002-SR-8.8.4.2.3-T6.4,
      *>    2002-SR-8.8.4.2.3-T6.5, 2014-SR-8.8.4.2.3-T6.1,
      *>    2014-SR-8.8.4.2.3-T6.2, 2014-SR-8.8.4.2.3-T6.3,
      *>    2014-SR-8.8.4.2.3-T6.4, 2014-SR-8.8.4.2.3-T6.5]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.11.3: Table 5 "indicates the ways in which
      *> conditions and logical operators may be combined and
      *> parenthesized."
      *> The control of the refusals of the pairs it does not permit: a
      *> simple-condition, AND, NOT, a left parenthesis, a
      *> simple-condition and a right parenthesis follow one another,
      *> each pair a permitted one. X is 1 and Y is 2, so the condition
      *> is true.
      *> Fails if the condition is refused or is false.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A1TBL5C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC 9 VALUE 1.
       01  Y PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-P.
           IF X = 1 AND NOT (Y = 1) DISPLAY "TRUE" END-IF
           STOP RUN.
