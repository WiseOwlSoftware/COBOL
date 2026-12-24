      *>--- conformance-case
      *> id: SR-8_8_4_11_3-T5-xor-first
      *> rules: [SR-8.8.4.11.3-T5.2]
      *> flag: {kind: syntax, at: {from: 2023}, why: "Table 5
      *>    states which elements may follow one another in a
      *>    condition"}
      *> control: condition_element_pairs_control
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.11.3, Table 5, the row of XOR, OR and AND: none
      *> may be first or last; each may be preceded only by a
      *> simple-condition or a right parenthesis, and followed only by
      *> a simple-condition, NOT or a left parenthesis. XOR is the
      *> first element of the marked condition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RC0F6D16.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC 9 VALUE 1.
       01  Y PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-P.
<<         IF XOR X = 1 DISPLAY "TRUE" END-IF
           STOP RUN.
