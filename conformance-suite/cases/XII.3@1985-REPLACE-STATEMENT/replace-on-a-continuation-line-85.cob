      *>--- conformance-case
      *> id: replace-on-a-continuation-line-85
      *> rules: [1985-GR-XII.3.4-11]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XII.3.4 GR11: "the indicator area of the introduced lines
      *> contains the same character as the line on which the text being
      *> replaced begins, unless that line contains a hyphen, in which
      *> case the introduced line contains a space"
      *> XX stands on a line with a hyphen in its indicator area. The
      *> two words that replace it stand on two lines, so a line is
      *> introduced; it has a space there, and PART-A and PART-B stay
      *> two words. With a hyphen they would be one, PART-APART-B, which
      *> the program also declares: BAD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPLHYPHN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  RESULT PIC X(3) VALUE "XXX".
       01  PART-A PIC X(2) VALUE "AA".
       01  PART-B PIC X(2) VALUE "BB".
       01  PART-APART-B PIC X(3) VALUE "BAD".
       PROCEDURE DIVISION.
           REPLACE ==XX== BY ==PART-A
               PART-B==.
       M-P.
           MOVE "ONE" TO RES
      -        ULT DISPLAY XX.
           DISPLAY RESULT.
           STOP RUN.
