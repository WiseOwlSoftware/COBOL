      *>--- conformance-case
      *> id: pb7804_condition_pairs_permitted
      *> rules: [1985-SR-VI.6.3.2.3-T1.2, 2002-SR-8.8.4.2.3-T6.2,
      *>    FMT-8.8.4.11.2, 1985-SR-VI.6.3.2.3-T1.5,
      *>    2002-SR-8.8.4.2.3-T6.5, 2014-SR-8.8.4.2.3-T6.1,
      *>    2014-SR-8.8.4.2.3-T6.2, 2014-SR-8.8.4.2.3-T6.3,
      *>    2014-SR-8.8.4.2.3-T6.4, 2014-SR-8.8.4.2.3-T6.5,
      *>    1985-SR-VI.6.3.2.3-T1.3, 2002-SR-8.8.4.2.3-T6.3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> ISO table of the combinations of conditions, logical operators
      *> and parentheses (1985 VI.6.3.2.3 Table 1, 2002 and 2014
      *> 8.8.4.2.3 Table 6, 2023 8.8.4.11.3 Table 5): NOT may follow
      *> AND, OR or a left parenthesis, a left parenthesis NOT. A is 3
      *> and B is 2, so both conditions are true.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7804CC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 3.
       01 B PIC 9(4) VALUE 2.
       01 C PIC 9(4) VALUE 0.
       01 E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF A = 3 AND NOT B = 3 DISPLAY "ONE".
           IF NOT (A = 2 OR (NOT B = 2)) DISPLAY "TWO".
           STOP RUN.
