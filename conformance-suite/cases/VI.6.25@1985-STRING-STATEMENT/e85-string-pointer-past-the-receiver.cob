      *>--- conformance-case
      *> id: e85-string-pointer-past-the-receiver
      *> rules: [1985-GR-VI.6.25.4-9]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.25.4 GR9: "Before each move of a character to the
      *> data item referenced by identifier-3, if the value associated
      *> with the data item referenced by identifier-4 is either less
      *> than one or exceeds the number of character positions in the
      *> data item referenced by identifier-3, no (further) data is
      *> transferred to the data item referenced by identifier-3, and
      *> the NOT ON OVERFLOW phrase, if specified, is ignored".
      *> R has 5 character positions. The pointer is 8 before the first
      *> move of a character: ON OVERFLOW, R keeps its content and the
      *> pointer stays 8 (GR7: it changes only by one for each
      *> character moved). The pointer 6 is the first value that
      *> exceeds the number of positions: the same.
      *> Fails if only a value less than one is looked for before the
      *> first move (FITS, or a store outside R), or if the pointer is
      *> set from the room that is left (another value than 8 or 6).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85STRPT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R PIC X(5) VALUE "*****".
       01  P PIC 99 VALUE 8.
       01  P-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM STRING-XY.
           MOVE 6 TO P.
           PERFORM STRING-XY.
           STOP RUN.
       STRING-XY.
           STRING "XY" DELIMITED BY SIZE INTO R WITH POINTER P
               ON OVERFLOW DISPLAY "OVERFLOW"
               NOT ON OVERFLOW DISPLAY "FITS"
           END-STRING.
           MOVE P TO P-E.
           DISPLAY R " POINTER" P-E.
