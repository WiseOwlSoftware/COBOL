      *>--- conformance-case
      *> id: copy-replacing-on-a-continuation-line-85
      *> rules: [1985-GR-XII.2.4-11]
      *> accept: [85]
      *> files: [CPYHYPH.cpy]
      *> source-format: fixed
      *>---
      *> §1985:XII.2.4 GR11: "the indicator area of the introduced line
      *> contains the same character as the line on which the text being
      *> replaced begins, unless that line contains a hyphen, in which
      *> case the introduced line contains a space"
      *> XX stands on a line of the library text with a hyphen in its
      *> indicator area. The two words that replace it stand on two
      *> lines, so a line is introduced; it has a space there, and the
      *> words PART-A and PART-B stay two. With a hyphen they would be
      *> one, PART-APART-B, which the program also declares: BAD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYHYPHN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  RESULT PIC X(3) VALUE "XXX".
       01  PART-A PIC X(2) VALUE "AA".
       01  PART-B PIC X(2) VALUE "BB".
       01  PART-APART-B PIC X(3) VALUE "BAD".
       PROCEDURE DIVISION.
       M-P.
           COPY CPYHYPH REPLACING ==XX== BY ==PART-A
               PART-B==.
           DISPLAY RESULT.
           STOP RUN.
