      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1_1-p5-legal
      *> rules: [SR-8.3.2.2-p5, 2002-SR-8.3.1.1.1-p5,
      *>    2014-SR-8.3.1.1.1-p5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-8_3_1_1_1-p5, and the exception of its
      *> rule: "With the exception of section-names, paragraph-names,
      *> and level-numbers, each user-defined word shall contain at
      *> least one basic letter or extended letter" (§2002:8.3.1.1.1,
      *> §2014:8.3.1.1.1, §2023:8.3.2.2). The data-names have one
      *> letter, in 1-2D the last character; the section-names 0000 and
      *> 9000 and the paragraph-names 0001, 100 and 9001 have none.
      *> Fails if a name of digits is refused where the exception
      *> holds, or a word that does not begin with a letter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIGNAMES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 1A.
          05 2B PIC X VALUE "1".
          05 3C PIC X VALUE "2".
       01 1-2D PIC X VALUE "3".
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
           DISPLAY "S9000 " 3C 1-2D.
