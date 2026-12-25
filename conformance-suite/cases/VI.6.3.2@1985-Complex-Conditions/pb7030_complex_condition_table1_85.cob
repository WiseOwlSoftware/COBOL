      *>--- conformance-case
      *> id: pb7030_complex_condition_table1_85
      *> rules: [1985-SR-VI.6.3.2.3-T1.1, 1985-SR-VI.6.3.2.3-T1.2,
      *>     1985-SR-VI.6.3.2.3-T1.3, 1985-SR-VI.6.3.2.3-T1.4,
      *>     1985-SR-VI.6.3.2.3-T1.5,
      *>    1985-GR-VI.6.3.4-p1]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.2.3 Table 1 ( combinations of conditions and
      *> logical operators): a simple condition may begin and end a
      *> condition, follow OR, NOT, AND or a left parenthesis and be
      *> followed by OR, AND or a right parenthesis (row 1); OR or AND
      *> follows a simple condition or a right parenthesis and is
      *> followed by a simple condition, NOT or a left parenthesis
      *> (row 2); NOT may begin a condition, follows OR, AND or a left
      *> parenthesis and is followed by a simple condition or a left
      *> parenthesis (row 3); a left parenthesis may begin a condition,
      *> follows OR, NOT, AND or a left parenthesis and is followed by
      *> a simple condition, NOT or a left parenthesis (row 4); a right
      *> parenthesis ends a condition, follows a simple condition or a
      *> right parenthesis and is followed by OR, AND or a right
      *> parenthesis (row 5). With A 1, B 5, C 3, D 9:
      *> L1 true, L2 false (NOT after AND, left parenthesis after NOT),
      *> L3 true (NOT first, left parenthesis after OR and after a left
      *> parenthesis), L4 false, L5 true (AND binds before OR),
      *> L6 false (parentheses override that).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7030D1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       01  B PIC 9 VALUE 5.
       01  C PIC 9 VALUE 3.
       01  D PIC 9 VALUE 9.
       PROCEDURE DIVISION.
       P1.
           IF (A = 1 AND (NOT B = 2 OR C = 4)) AND NOT (D = 4)
               DISPLAY "L1 TRUE" ELSE DISPLAY "L1 FALSE".
           IF A = 1 AND NOT (B = 5)
               DISPLAY "L2 TRUE" ELSE DISPLAY "L2 FALSE".
           IF NOT (A = 1 AND B = 5) OR ((C = 3))
               DISPLAY "L3 TRUE" ELSE DISPLAY "L3 FALSE".
           IF NOT ((A = 1) OR B = 5)
               DISPLAY "L4 TRUE" ELSE DISPLAY "L4 FALSE".
           IF A = 1 OR B = 2 AND C = 9
               DISPLAY "L5 TRUE" ELSE DISPLAY "L5 FALSE".
           IF (A = 1 OR B = 2) AND C = 9
               DISPLAY "L6 TRUE" ELSE DISPLAY "L6 FALSE".
           STOP RUN.
