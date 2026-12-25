      *>--- conformance-case
      *> id: SR-8_8_4_11_3-T5-88
      *> rules: [SR-8.8.4.11.3-T5.1, 1985-SR-VI.6.3.2.3-T1.1,
      *>    2002-SR-8.8.4.2.3-T6.1, 2014-SR-8.8.4.2.3-T6.1]
      *> flag: {kind: syntax, at: {from: 85}, why: "a table
      *>    states which elements may follow one another in a
      *>    condition"}
      *> control: condition_element_pairs_control
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.11.3, Table 5, the row of the simple-condition: it
      *> may be followed only by XOR, OR, AND or a right parenthesis.
      *> Two simple-conditions follow one another in the marked
      *> condition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R25F3CA4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC 9 VALUE 1.
       01  Y PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-P.
<<         IF X NUMERIC Y NUMERIC DISPLAY "TRUE" END-IF
           STOP RUN.
