      *>--- conformance-case
      *> id: pb2024-required-word-omitted
      *> rules: [SR-8.3.2.4.2-1, SR-8.3.2.4.2-p1, GR-8.3.2.4.1-p2,
      *>    2014-SR-8.3.1.1.3.1-1, 2014-SR-8.3.1.1.3.1-p1,
      *>    2002-SR-8.3.1.1.3.1-p1, 2002-SR-8.3.1.1.3.1-1]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the general format
      *>    of MOVE underlines TO, so the omission is seen in the text"}
      *> control: pb2024-required-word-written
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.3.1 p1, §2014:8.3.1.1.3.1 p1, §2023:8.3.2.4.2
      *> p1: "A required word is a word whose presence is required
      *> when the format in which the word appears is used"; a
      *> keyword is one, "uppercase and underlined" within each
      *> format.
      *> The marked statement leaves out TO, which Format 1 of the
      *> MOVE statement underlines (§2023:14.9.25.2) and no bracket
      *> encloses (§2023:5.2.6).
      *> Fails if a compiler takes the statement without the word.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2024R1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(4) VALUE "ABCD".
       01 WS-B PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
       MAIN-P.
<<         MOVE WS-A WS-B.
           DISPLAY WS-B.
           STOP RUN.
