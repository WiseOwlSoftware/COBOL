*>--- conformance-case
*> id: same_as_a_group_holding_the_table
*> rules: [SR-13.18.49.3-5, 2014-SR-13.18.49.2-5,
*>    2002-SR-13.16.47.2-5]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:13.18.49.3 SR5: "The description of data-name-1 shall
*> not contain an OCCURS clause. However, items subordinate to
*> data-name-1 may contain OCCURS clauses."
*> The control of pb7724-same-as-target-with-occurs: the same
*> program with the violation removed (data-name-1 has no OCCURS
*> clause).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C070.
      *> 13.18.49.3 SR5 (2002 13.16.47.2 SR5, 2014 13.18.49.2 SR5): "The description of
      *> data-name-1 shall not contain an OCCURS clause."
      *> The refusal cites the rule of the edition in force (kb/Work PB7724).
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 H PIC X(3).
       01 Y SAME AS H.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
