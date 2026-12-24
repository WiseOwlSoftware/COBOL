      *>--- conformance-case
      *> id: replace-directly-after-a-period
      *> rules: [SR-7.2.4.3-2, 2014-SR-7.2.3.2-2, 2002-SR-7.1.3.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: replace_after_a_space_without_a_directive
      *> source-format: fixed
      *>---
      *> §2023:7.2.4.3 SR2: "A REPLACE statement shall be preceded by a
      *> space except when it is the first statement in a compilation
      *> group."
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPLW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AAA PIC X(3) VALUE "AAA".
       01 BBB PIC X(3) VALUE "BBB".
       PROCEDURE DIVISION.
           DISPLAY AAA.
<<         CONTINUE.REPLACE ==XX1== BY ==BBB==.
           DISPLAY BBB.
           STOP RUN.
