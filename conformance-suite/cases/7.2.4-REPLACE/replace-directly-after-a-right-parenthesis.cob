      *>--- conformance-case
      *> id: replace-directly-after-a-right-parenthesis
      *> rules: [SR-7.2.4.3-2, 2014-SR-7.2.3.2-2, 2002-SR-7.1.3.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: replace-directly-after-a-right-parenthesis-control
      *> source-format: fixed
      *>---
      *> §2023:7.2.4.3 SR2, §2014:7.2.3.2 SR2 and §2002:7.1.3.2 SR2: "A
      *> REPLACE statement shall be preceded by a space except when it
      *> is the first statement in a compilation group."
      *> The word REPLACE follows a right parenthesis. "The COBOL
      *> characters right and left parentheses are separators"
      *> (§2002:8.3.2 item 4), which need no space after them, so the
      *> line breaks no other rule, as a period with no space after it
      *> would.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPLPAR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T VALUE "ABC".
          05 E PIC X OCCURS 3.
       01 BBB PIC X(3) VALUE "BBB".
       PROCEDURE DIVISION.
       MAIN-P.
<<         DISPLAY E (2)REPLACE ==XX1== BY ==BBB==.
           DISPLAY XX1
           STOP RUN.
