      *>--- conformance-case
      *> id: value-values-are-at-a-data-item-85
      *> rules: [1985-GR-VI.5.15.5-2]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the entry is in the text"}
      *> control: value-clauses-that-comply-85
      *> source-format: fixed
      *>---
      *> §1985:VI.5.15.5 GR2: "Format 2 can be used only in connection
      *> with condition-names". The words VALUES ARE belong to format 2;
      *> format 1 has VALUE IS. The marked entry of a data item has one
      *> literal, so only the words are wrong.
      *> Fails if the compiler takes VALUES ARE for VALUE IS everywhere
      *> and refuses only a list of literals or a THRU phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1006VA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9(2) VALUE 99.
       01  C1 PIC 9 VALUE 5.
           88  C5 VALUE 5.
<<     01  N PIC 9 VALUES ARE 5.
       01  A PIC X(4).
       01  B REDEFINES A.
           05  B1.
               10  B2 PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "WXYZ" TO A.
           IF C5 DISPLAY "C5".
           IF W = 99 AND N = 5 DISPLAY "W N".
           DISPLAY B2.
           STOP RUN.
