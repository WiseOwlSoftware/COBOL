      *>--- conformance-case
      *> id: pb569-picture-comma-not-last
      *> rules: [SR-13.18.40.3-7, 2014-SR-13.18.40.2-7,
      *>    2002-SR-13.16.38.2-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb569-picture-comma-not-last-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR7: "If the symbol ',' or the symbol '.' is
      *> the last symbol of character-string-1, the PICTURE clause shall
      *> be the last clause of the data description entry"
      *> (§2014:13.18.40.2 SR7 and §2002:13.16.38.2 SR8 the same). In
      *> the marked line the first comma is followed by a comma, so it
      *> is a picture symbol; the second is followed by a space, so it
      *> is a separator (§2023:8.3.5). Character-string-1 is 999, and
      *> the USAGE clause follows it. A compiler that checks the period
      *> only takes it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB569N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  W1 PIC 999,, USAGE DISPLAY.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 12 TO W1.
           DISPLAY "[" W1 "]".
           STOP RUN.
