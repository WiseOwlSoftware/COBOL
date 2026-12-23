      *>--- conformance-case
      *> id: pb7804-condition-right-parenthesis-after-not
      *> rules: [1985-SR-VI.6.3.2.3-T1.5, 2002-SR-8.8.4.2.3-T6.5,
      *>    FMT-8.8.4.11.2, 2014-SR-8.8.4.2.3-T6.3,
      *>    2014-SR-8.8.4.2.3-T6.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO table of the combinations of conditions, logical operators
      *> and parentheses (1985 VI.6.3.2.3 Table 1, 2002 and 2014
      *> 8.8.4.2.3 Table 6, 2023 8.8.4.11.3 Table 5): a right
      *> parenthesis may follow a simple condition or a right
      *> parenthesis only. The permitted pairs run in
      *> pb7804_condition_pairs_permitted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7804CP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 3.
       01 B PIC 9(4) VALUE 2.
       01 C PIC 9(4) VALUE 0.
       01 E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF (A = 3 AND NOT) DISPLAY "X".
           STOP RUN.
