      *>--- conformance-case
      *> id: SR-8_8_4_11_3-T5-not-xor
      *> rules: [SR-8.8.4.11.3-T5.3]
      *> flag: {kind: syntax, at: {from: 2023}, why: "Table 5
      *>    states which elements may follow one another in a
      *>    condition"}
      *> control: condition_element_pairs_control
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.11.3, Table 5, the row of NOT: it may be first,
      *> not last; it may be preceded only by XOR, OR, AND or a left
      *> parenthesis, and followed only by a simple-condition or a left
      *> parenthesis. In the marked condition XOR follows NOT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R94E1E64.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC 9 VALUE 1.
       01  Y PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-P.
<<         IF X = 1 AND NOT XOR Y = 2 DISPLAY "TRUE" END-IF
           STOP RUN.
