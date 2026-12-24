      *>--- conformance-case
      *> id: suite14-utc-format-lowercase-z
      *> rules: [2014-GR-15.3.1.2.3-p1, GR-15.3.3.5-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.3.1.2.3 p1: "followed by a single uppercase 'Z'
      *> character"
      *> The format ends in a lowercase z. A compiler that accepts the
      *> program fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1LFV9AJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(40).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION FORMATTED-TIME("hhmmssz" 3600)
               TO T
           STOP RUN.
