      *>--- conformance-case
      *> id: word-directly-after-a-right-parenthesis-85
      *> rules: [1985-SR-IV.4.2.1-9]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IV.4.2.1 SR9: "The separator space may optionally
      *> immediately follow any separator except the opening
      *> quotation mark." The right parenthesis is a separator
      *> (SR4), so the space after it may be left out: the word TO
      *> stands directly after the subscript. The second occurrence,
      *> BB, is moved. Fails if a space is required after each right
      *> parenthesis.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M133RPAR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-T VALUE "AABBCC".
           05  W-E PIC XX OCCURS 3 TIMES.
       01  W-X PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       P1.
           MOVE W-E (2)TO W-X.
           DISPLAY W-X.
           STOP RUN.
