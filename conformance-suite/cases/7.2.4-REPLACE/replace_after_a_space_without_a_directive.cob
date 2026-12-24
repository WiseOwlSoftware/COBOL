      *>--- conformance-case
      *> id: replace_after_a_space_without_a_directive
      *> rules: [SR-7.2.4.3-10, SR-7.3.3-8, 2014-SR-7.2.3.2-10,
      *>    2014-SR-7.3.2-8, SR-7.2.4.3-3, 2014-SR-7.2.3.2-3,
      *>    SR-7.2.4.3-2, 2002-SR-7.1.3.2-3, 2014-SR-7.2.3.2-2,
      *>    2002-SR-7.1.3.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.2.4.3 SR2, SR3 and SR10: a space precedes the
      *> statement, pseudo-text-1 has a text-word, and no directive
      *> stands in the statement.
      *> The control of 4 flagged tests.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPLW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AAA PIC X(3) VALUE "AAA".
       01 BBB PIC X(3) VALUE "BBB".
       PROCEDURE DIVISION.
           DISPLAY AAA.
           CONTINUE.
       REPLACE ==XX1== BY ==BBB==.
           DISPLAY XX1.
           STOP RUN.
