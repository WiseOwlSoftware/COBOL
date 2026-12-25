      *>--- conformance-case
      *> id: SR-8_8_4_11_3-T5-not-last
      *> rules: [SR-8.8.4.11.3-T5.3, 1985-SR-VI.6.3.2.3-T1.3,
      *>    2002-SR-8.8.4.2.3-T6.3, 2014-SR-8.8.4.2.3-T6.3]
      *> flag: {kind: syntax, at: {from: 85}, why: "a table
      *>    states which elements may follow one another in a
      *>    condition"}
      *> control: condition_element_pairs_control
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.11.3, Table 5, the row of NOT: it may be first,
      *> not last; it may be preceded only by XOR, OR, AND or a left
      *> parenthesis, and followed only by a simple-condition or a left
      *> parenthesis. NOT is the last element of the marked condition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RBCF8B1C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC 9 VALUE 1.
       01  Y PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-P.
<<         IF X = 1 AND NOT DISPLAY "TRUE" END-IF
           STOP RUN.
