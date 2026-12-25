      *>--- conformance-case
      *> id: r85-unstring-overflow-without-the-phrase
      *> rules: [1985-GR-VI.6.27.4-18]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.27.4 GR18: "When an overflow condition exists, the
      *> UNSTRING operation is terminated, the NOT ON OVERFLOW phrase,
      *> if specified, is ignored and control is transferred to the end
      *> of the UNSTRING statement or, if the ON OVERFLOW phrase is
      *> specified, to imperative-statement-1."
      *> Characters of S are left when A has been filled: an overflow
      *> condition. There is no ON OVERFLOW phrase, so the statement
      *> behind END-UNSTRING is the next one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85UNOV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S PIC X(5) VALUE "AB,CD".
       01  A PIC X(2) VALUE "??".
       PROCEDURE DIVISION.
       P1.
           UNSTRING S DELIMITED BY "," INTO A
               NOT ON OVERFLOW DISPLAY "NOT ON OVERFLOW"
           END-UNSTRING
           DISPLAY "A = " A.
           MOVE "??" TO A.
           UNSTRING S DELIMITED BY "," INTO A.
           DISPLAY "A = " A.
           STOP RUN.
