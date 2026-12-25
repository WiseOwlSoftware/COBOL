      *>--- conformance-case
      *> id: sort_optional_words_left_out
      *> rules: [FMT-14.9.40.2, 2014-FMT-14.9.36.1, 2002-FMT-14.8.36.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.2 (§2014:14.9.36.1, §2002:14.8.36.1): ON, KEY,
      *> WITH, IN, ORDER, COLLATING, FOR and IS are optional words. The
      *> first SORT keeps the order of the elements with one key
      *> (§2023:14.9.40.4 GR3); the second has a numeric key, which a
      *> sequence for alphanumeric keys does not touch; the third is
      *> ascending in the sequence of A1, where B is before C and C
      *> before A; so is the fourth, with a national key and the
      *> sequence N1. Fails if one of the words is demanded.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SORTOPTW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS S1.
       SPECIAL-NAMES.
           ALPHABET S1 IS STANDARD-1
           ALPHABET A1 IS "BCA"
           ALPHABET N1 FOR NATIONAL IS N"BCA".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 4 TIMES.
             10 K PIC X.
             10 V PIC 9.
       01 U.
          05 F OCCURS 3 TIMES.
             10 L PIC X.
       01 W.
          05 G OCCURS 3 TIMES.
             10 M PIC N.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "B1A2B3A4" TO T
           SORT E ASCENDING K DUPLICATES
           DISPLAY T
           SORT E DESCENDING V DUPLICATES
               SEQUENCE ALPHANUMERIC A1
           DISPLAY T
           MOVE "A" TO L (1)
           MOVE "C" TO L (2)
           MOVE "B" TO L (3)
           SORT F ASCENDING L DUPLICATES SEQUENCE A1
           DISPLAY U
           MOVE N"A" TO M (1)
           MOVE N"C" TO M (2)
           MOVE N"B" TO M (3)
           SORT G ASCENDING M SEQUENCE NATIONAL N1
           IF M (1) = N"B" AND M (2) = N"C" AND M (3) = N"A"
               DISPLAY "NATIONAL"
           ELSE
               DISPLAY "WRONG ORDER"
           END-IF
           STOP RUN.
