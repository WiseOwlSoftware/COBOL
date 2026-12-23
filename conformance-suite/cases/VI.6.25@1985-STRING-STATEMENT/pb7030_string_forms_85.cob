      *>--- conformance-case
      *> id: pb7030_string_forms_85
      *> rules: [1985-SR-VI.6.25.3-1, 1985-SR-VI.6.25.3-2,
      *>     1985-SR-VI.6.25.3-3,
      *>     1985-SR-VI.6.25.3-4, 1985-SR-VI.6.25.3-5,
      *>     1985-SR-VI.6.25.3-6, 1985-GR-VI.6.25.4-1,
      *>     1985-GR-VI.6.25.4-6, 1985-GR-VI.6.25.4-7,
      *>     1985-FMT-VI.6.25.2, 2014-FMT-14.9.39.1]
      *> accept: [85, 2014]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.25.3 SR1 - literal sending items are not ALL
      *> figurative constants. SR2 - every literal is nonnumeric and
      *> every identifier but the POINTER item is USAGE DISPLAY (the
      *> default). SR3, SR4 - the receiving item R is a whole, unedited,
      *> unjustified alphanumeric item. SR5 - the POINTER item PTR is PIC
      *> 99, an elementary integer with room for 1 plus the 10
      *> characters of R. SR6 - a numeric sending item (N, PIC 99) is an
      *> integer without P.
      *> §1985:VI.6.25.4 GR1, GR7 - the characters of each sending item,
      *> up to its delimiter, go one at a time into R from the pointer
      *> position and the pointer rises by one for each: S1 stores ABC,
      *> the literal "-" and the 2 digits of N: ABC-12; the rest of R
      *> was space filled before. GR6 - with no POINTER phrase the first
      *> position is 1: S8 stores AB over the first two characters of
      *> an R full of X and leaves the rest: ABXXXXXXXX.
      *> POINTER: S2 with PTR 7 stores XY at 7 and 8, PTR 9; S3 (WITH
      *> omitted) stores Z at 9, PTR 10. DELIMITED BY a literal or an
      *> identifier takes the characters before its first occurrence:
      *> S4 HELLO, S5 AB. §1985:VI.6.25.2 - ON OVERFLOW: S6 stores
      *> only ABCD of ABCDEFG into a 4 character item and takes the ON
      *> OVERFLOW phrase; S7 (ON omitted) fits and takes NOT OVERFLOW.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7030X1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R PIC X(10).
       01  R3 PIC X(4).
       01  PTR PIC 99.
       01  EP PIC Z9.
       01  A PIC X(3) VALUE "ABC".
       01  N PIC 99 VALUE 12.
       01  SP PIC X VALUE "/".
       PROCEDURE DIVISION.
       P1.
           MOVE SPACES TO R.
           STRING A DELIMITED BY SIZE "-" DELIMITED BY SIZE
               N DELIMITED BY SIZE INTO R.
           DISPLAY "S1 " R.
           MOVE 7 TO PTR.
           STRING "XY" DELIMITED BY SIZE INTO R WITH POINTER PTR.
           MOVE PTR TO EP
           DISPLAY "S2 " R " P" EP.
           STRING "Z" DELIMITED BY SIZE INTO R POINTER PTR.
           MOVE PTR TO EP
           DISPLAY "S3 " R " P" EP.
           MOVE SPACES TO R.
           STRING "HELLO WORLD" DELIMITED BY " " INTO R.
           DISPLAY "S4 " R.
           MOVE SPACES TO R.
           STRING "AB/CD" DELIMITED BY SP INTO R.
           DISPLAY "S5 " R.
           MOVE SPACES TO R3.
           STRING "ABCDEFG" DELIMITED BY SIZE INTO R3
               ON OVERFLOW DISPLAY "S6 OVERFLOW"
               NOT ON OVERFLOW DISPLAY "S6 OK"
           END-STRING.
           DISPLAY "S6 " R3.
           MOVE SPACES TO R3.
           STRING "AB" DELIMITED BY SIZE INTO R3
               OVERFLOW DISPLAY "S7 OVERFLOW"
               NOT OVERFLOW DISPLAY "S7 OK"
           END-STRING.
           DISPLAY "S7 " R3.
           MOVE "XXXXXXXXXX" TO R.
           STRING "AB" DELIMITED BY SIZE INTO R.
           DISPLAY "S8 " R.
           STOP RUN.
