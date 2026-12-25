      *>--- conformance-case
      *> id: suite02-class-more-characters-than-set-control
      *> rules: [2002-SR-12.2.6.2-17, 2014-SR-12.3.6.2-17,
      *>    SR-12.3.7.3-17]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> suite02-class-more-characters-than-set:
      *> the ends of the range are the first and the last character of
      *> STANDARD-1. Of a native set in the order of ASCII, 128
      *> characters stand from the one to the other, as many as the
      *> set has; of one in the order of EBCDIC fewer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02CMK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS STANDARD-1
           CLASS C1 IS 1 THRU 128 IN AL.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "END"
           STOP RUN.
