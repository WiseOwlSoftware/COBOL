      *>--- conformance-case
      *> id: continued-literal-and-word-at-any-margin-r-85
      *> rules: [1985-SR-IV.7.2.2-p2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IV.7.2.2: for a nonnumeric literal without its closing
      *> quotation mark "the continuation starts with the character
      *> immediately after that quotation mark. All spaces at the end of
      *> the continued line are considered part of the literal." How
      *> many spaces those are depends on margin R, which the
      *> implementor sets, so the program counts them: more than the
      *> characters AB stand before CD, and the last of them is a space.
      *> A compiler that drops the spaces has N 2, one that keeps the
      *> quotation mark has it before CD.
      *> A word is continued at "the last nonblank character of the
      *> preceding line, excluding intervening comment lines or blank
      *> lines": the name is LONG-NAME although a comment line and a
      *> blank line stand between its parts.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONTANYR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 999 VALUE 0.
       01  LONG-NAME PIC X(3) VALUE "XYZ".
       01  W PIC X(160) VALUE "AB
      -    "CD".
       PROCEDURE DIVISION.
       MAIN-P.
           INSPECT W TALLYING N FOR CHARACTERS BEFORE INITIAL "CD".
           IF N > 2 AND W (N:1) = SPACE
               DISPLAY "SPACES KEPT"
           ELSE
               DISPLAY "WRONG".
           DISPLAY LONG-
      *    A COMMENT LINE BETWEEN THE PARTS OF THE NAME

      -    NAME.
           STOP RUN.
