      *>--- conformance-case
      *> id: replace-directly-after-a-right-parenthesis-control
      *> rules: [SR-7.2.4.3-2, 2014-SR-7.2.3.2-2, 2002-SR-7.1.3.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of replace-directly-after-a-right-parenthesis: a
      *> space precedes the REPLACE statement, which stands in the
      *> middle of a sentence: it "may be specified anywhere in source
      *> text or in library text that a character-string or a separator
      *> ... may appear" (§2002:7.1.3.2 SR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPLPARC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T VALUE "ABC".
          05 E PIC X OCCURS 3.
       01 BBB PIC X(3) VALUE "BBB".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY E (2) REPLACE ==XX1== BY ==BBB==.
           DISPLAY XX1
           STOP RUN.
