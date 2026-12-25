      *>--- conformance-case
      *> id: SR-8_8_4_11_3-T5-and-first
      *> rules: [SR-8.8.4.11.3-T5.2, 1985-SR-VI.6.3.2.3-T1.2,
      *>    2002-SR-8.8.4.2.3-T6.2, 2014-SR-8.8.4.2.3-T6.2]
      *> flag: {kind: syntax, at: {from: 85}, why: "a table
      *>    states which elements may be first and last in a
      *>    condition"}
      *> control: condition_element_pairs_control
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.11.3, Table 5 (§1985:VI.6.3.2.3 Table 1,
      *> §2002:8.8.4.2.3 and §2014:8.8.4.2.3 Table 6), the row of AND:
      *> "May element be first?" No. AND is the first element of the
      *> marked condition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8PANDF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC 9 VALUE 1.
       01  Y PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-P.
<<         IF AND X = 1 DISPLAY "TRUE" END-IF
           STOP RUN.
