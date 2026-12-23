      *>--- conformance-case
      *> id: pb7772-refmod-zero-length-2014
      *> rules: [2014-GR-8.4.2.3.3-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7772 - a zero length at 2014. §2014:8.4.2.3.3 GR5c:
      *> "The evaluation of length shall result in a positive nonzero
      *> integer." The 2014 text has no exception
      *> and no REF-MOD-ZERO-LENGTH directive (§2023:7.3.23 brings it),
      *> so the refusal gives the rule and sends the program to no
      *> directive. Expected: COBOL2670 whose reason ends at the
      *> citation. Why it can fail: the message goes on to say that a
      *> directive 2014 does not have is not on.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7772RM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T    PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY T(2:0)
           STOP RUN.
