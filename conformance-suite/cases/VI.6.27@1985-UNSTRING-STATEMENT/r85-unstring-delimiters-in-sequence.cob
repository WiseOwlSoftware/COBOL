      *>--- conformance-case
      *> id: r85-unstring-delimiters-in-sequence
      *> rules: [1985-GR-VI.6.27.4-12]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.27.4 GR12: "Each delimiter is applied to the
      *> sending field in the sequence specified in the UNSTRING
      *> statement."
      *> In "A--B" the delimiter "-" is written first and matches the
      *> first hyphen, then the second one, so "--" never matches: the
      *> second area gets the characters between two contiguous
      *> delimiters, spaces (GR9). With "--" first the two hyphens are
      *> one delimiter, and C is not reached.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85UNSQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S PIC X(4) VALUE "A--B".
       01  A PIC X(2).
       01  B PIC X(2).
       01  C PIC X(2).
       PROCEDURE DIVISION.
       P1.
           MOVE "??" TO A B C.
           UNSTRING S DELIMITED BY "-" OR "--" INTO A B C.
           DISPLAY "[" A "][" B "][" C "]".
           MOVE "??" TO A B C.
           UNSTRING S DELIMITED BY "--" OR "-" INTO A B C.
           DISPLAY "[" A "][" B "][" C "]".
           STOP RUN.
