      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1_1-p5
      *> rules: [SR-8.3.2.2-p5, 2002-SR-8.3.1.1.1-p5,
      *>    2014-SR-8.3.1.1.1-p5]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-8_3_1_1_1-p5-legal
      *>---
      *> §2002:8.3.1.1.1, §2014:8.3.1.1.1 and §2023:8.3.2.2: "With the
      *> exception of section-names, paragraph-names, and
      *> level-numbers, each user-defined word shall contain at least
      *> one basic letter or extended letter." The marked entry names a
      *> data item 1-2, which has none. In the control the name is
      *> 1-2D.
      *> Fails if only the names of directives are held to the rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROG1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 1A.
          05 2B PIC X VALUE "1".
          05 3C PIC X VALUE "2".
<<     01 1-2 PIC X VALUE "3".
       PROCEDURE DIVISION.
       0000 SECTION.
       0001.
           PERFORM 100.
           PERFORM 9000.
           STOP RUN.
       100.
           DISPLAY "P100 " 2B.
       9000 SECTION.
       9001.
           DISPLAY "S9000 " 3C.
