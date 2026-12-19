      *>--- conformance-case
      *> id: 2002-GR-C_1-p1
      *> rules: [2002-GR-C.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:C.1 p1 (?). An output test: the program must translate
      *> and run at 2002 and DISPLAY exactly the lines its .out holds,
      *> the outcome the rule requires. Placed from written and run by
      *> the review pass of the suite-2002 stage 1 (kb/Work PB7257), its
      *> verdict on the earlier test WRONG: Upper- and lowercase forms
      *> of a letter are the same letter in a user-defined word, so
      *> Letters-Az and letters-az are one name and the unqualified
      *> reference is ambiguous (8.4.1.1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UDWREP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Letters-Az PIC X(5) VALUE "ABCDE".
       01 Mixed-Word-Q PIC X(3) VALUE "XYZ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY mixed-word-q
           DISPLAY LETTERS-AZ
           STOP RUN.
