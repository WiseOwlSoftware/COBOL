      *>--- conformance-case
      *> id: suite14_picture_locale_validate
      *> rules: [GR-13.18.40.4-19, 2014-GR-13.18.40.3-18,
      *>    2002-GR-13.16.38.3-18]
      *> accept: {from: 2002}
      *> requires: [A.4.9, A.4.14]
      *> source-format: fixed
      *>---
      *> §2014:13.18.40.3 GR18, of a PICTURE clause with the LOCALE
      *> phrase: "The PICTURE clause takes effect during the format
      *> validation stage of the execution of a VALIDATE statement that
      *> refers directly or indirectly to the subject of the entry."
      *> The status item S gets E when N is invalid on format, and is
      *> initialized to a space when it is not (§2014:13.18.62.3 GR6).
      *> GOOD: the content of N is the result of editing 5 by the
      *> same PICTURE clause and locale, so it is valid in whatever
      *> locale is current; it is one digit, for the size of a group is
      *> the locale's. BAD: A is moved to the group. A is a
      *> digit in no locale, so the VALIDATE statement finds N invalid.
      *> Before each VALIDATE statement S is *, so the group move by
      *> itself raises nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14PLVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  N PIC 9 LOCALE SIZE 1.
       01  S PIC X VALIDATE-STATUS IS "E" WHEN ERROR
           ON FORMAT FOR N.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "*" TO S
           MOVE 5 TO N
           DISPLAY "GOOD BEFORE [" S "]"
           VALIDATE R
           DISPLAY "GOOD AFTER [" S "]"
           MOVE "*" TO S
           MOVE "A" TO R
           DISPLAY "BAD BEFORE [" S "]"
           VALIDATE R
           DISPLAY "BAD AFTER [" S "]"
           MOVE "*" TO S
           VALIDATE N
           DISPLAY "ITEM ITSELF [" S "]"
           STOP RUN.
