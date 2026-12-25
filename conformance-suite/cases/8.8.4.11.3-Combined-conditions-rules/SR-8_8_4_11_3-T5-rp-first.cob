      *>--- conformance-case
      *> id: SR-8_8_4_11_3-T5-rp-first
      *> rules: [SR-8.8.4.11.3-T5.5, 1985-SR-VI.6.3.2.3-T1.5,
      *>    2002-SR-8.8.4.2.3-T6.5, 2014-SR-8.8.4.2.3-T6.5]
      *> flag: {kind: syntax, at: {from: 85}, why: "a table
      *>    states which elements may be first and last in a
      *>    condition"}
      *> control: condition_element_pairs_control
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.11.3, Table 5 (§1985:VI.6.3.2.3 Table 1,
      *> §2002:8.8.4.2.3 and §2014:8.8.4.2.3 Table 6), the row of the
      *> right parenthesis: "May element be first?" No. A right
      *> parenthesis is the first element of the marked condition.
      *> A first right parenthesis has no left one, so the marked line
      *> breaks the rule of balanced parentheses too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8PRPF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC 9 VALUE 1.
       01  Y PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-P.
<<         IF ) X = 1 DISPLAY "TRUE" END-IF
           STOP RUN.
