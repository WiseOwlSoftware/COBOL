      *>--- conformance-case
      *> id: packed-digits-fewer-characters-than-digits-85
      *> rules: [1985-GR-VI.5.14.4-9]
      *> accept: [85]
      *> requires: [A.3-23]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.14.4 GR9: "each digit position must occupy the
      *> minimum possible configuration in computer storage." A digit
      *> of radix 10 needs four bits and not a character. The group G
      *> holds the item P of 15 digits alone, and INSPECT counts the
      *> character positions of G: fewer than 15. Fails if a packed
      *> item has one character for each digit, as an item of usage
      *> DISPLAY has.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PACKFEW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  P PIC 9(15) USAGE IS PACKED-DECIMAL.
       01  N PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 0 TO P.
           INSPECT G TALLYING N FOR CHARACTERS.
           IF N < 15
               DISPLAY "FEWER CHARACTERS THAN DIGITS"
           ELSE
               DISPLAY "A CHARACTER FOR EACH DIGIT".
           STOP RUN.
