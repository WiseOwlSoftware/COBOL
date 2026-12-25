      *>--- conformance-case
      *> id: nested_parentheses_innermost_first
      *> rules: [GR-8.8.1.2-1, 2014-GR-8.8.1.1-1, 2002-GR-8.8.1.1-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.8.1.2 (1), §2014:8.8.1.1 (1), §2002:8.8.1.1 (1): the
      *> operations in the innermost parentheses are executed first,
      *> and their result is one operand of the next.
      *> 1: 3 - 1 = 2, 8 - 2 = 6, 20 - 6 = 14, 100 - 14 = 86. Without
      *> the inner parentheses it is 100 - (20 - 8 - 3 - 1) = 92,
      *> without any 68.
      *> 2: 5 - 2 = 3, 4 * 3 = 12, 3 + 12 = 15, 2 * 15 = 30. Without
      *> the inner parentheses it is 2 * (3 + 20 - 2) = 42.
      *> 3: (7 - 2) * (9 - (6 - 4)) - 1 = 5 * 7 - 1 = 34. Without the
      *> innermost it is 5 * (9 - 6 - 4) - 1 = -6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NESTPAR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 99 VALUE 20.
       01  B PIC 99 VALUE 8.
       01  C PIC 99 VALUE 3.
       01  R PIC S9(4).
       01  E PIC -ZZ9.
       PROCEDURE DIVISION.
       P1.
           COMPUTE R = 100 - (A - (B - (C - 1)))
           MOVE R TO E
           DISPLAY "1 " E
           COMPUTE R = 2 * (C + 4 * (5 - 2))
           MOVE R TO E
           DISPLAY "2 " E
           COMPUTE R = ((7 - 2) * (9 - (6 - 4))) - 1
           MOVE R TO E
           DISPLAY "3 " E
           STOP RUN.
