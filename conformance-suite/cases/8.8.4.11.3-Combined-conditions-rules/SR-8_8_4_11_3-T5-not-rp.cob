      *>--- conformance-case
      *> id: SR-8_8_4_11_3-T5-not-rp
      *> rules: [SR-8.8.4.11.3-T5.3, SR-8.8.4.11.3-T5.5,
      *>    1985-SR-VI.6.3.2.3-T1.3, 1985-SR-VI.6.3.2.3-T1.5,
      *>    2002-SR-8.8.4.2.3-T6.3, 2002-SR-8.8.4.2.3-T6.5,
      *>    2014-SR-8.8.4.2.3-T6.3, 2014-SR-8.8.4.2.3-T6.5]
      *> flag: {kind: syntax, at: {from: 85}, why: "a table
      *>    states which elements may follow one another in a
      *>    condition"}
      *> control: condition_element_pairs_control
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.11.3, Table 5, the row of the right parenthesis:
      *> it may be immediately preceded only by a simple-condition or
      *> a right parenthesis; the row of NOT: it may be immediately
      *> followed only by a simple-condition or a left parenthesis.
      *> In the marked condition a right parenthesis follows NOT.
      *> Every other pair of the condition is a permitted one, its
      *> first and last elements may stand there, and its parentheses
      *> correspond.
      *> Fails if NOT is taken directly before a right parenthesis.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T5NOTRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
<<         IF X = 1 AND (NOT ) DISPLAY "TRUE" END-IF
           STOP RUN.
