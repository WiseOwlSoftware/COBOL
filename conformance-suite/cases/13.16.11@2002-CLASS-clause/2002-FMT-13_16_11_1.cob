      *>--- conformance-case
      *> id: 2002-FMT-13_16_11_1
      *> rules: [FMT-13.18.11.2, 2002-FMT-13.16.11.1,
      *>    2014-GR-13.18.11.3-3, 2002-GR-13.16.11.3-3]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.11.1 (CLASS clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:13.18.11.2 has the same seven alternatives. Fails if one
      *> of them is refused or accepts the content that is not of its
      *> class.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSFMT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET STD1 IS STANDARD-1
           CLASS HEXD IS "0" THRU "9" "A" THRU "F".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 F1 PIC X(3) CLASS IS NUMERIC.
          05 F2 PIC X(3) CLASS IS ALPHABETIC.
          05 F3 PIC X(3) CLASS IS ALPHABETIC-LOWER.
          05 F4 PIC X(3) CLASS IS ALPHABETIC-UPPER.
          05 F5 PIC X(3) CLASS IS BOOLEAN.
          05 F6 PIC X(3) CLASS IS STD1.
          05 F7 PIC X(3) CLASS IS HEXD.
       01 S.
          05 S1 PIC X VALIDATE-STATUS "E" WHEN ERROR ON CONTENT FOR F1.
          05 S2 PIC X VALIDATE-STATUS "E" WHEN ERROR ON CONTENT FOR F2.
          05 S3 PIC X VALIDATE-STATUS "E" WHEN ERROR ON CONTENT FOR F3.
          05 S4 PIC X VALIDATE-STATUS "E" WHEN ERROR ON CONTENT FOR F4.
          05 S5 PIC X VALIDATE-STATUS "E" WHEN ERROR ON CONTENT FOR F5.
          05 S6 PIC X VALIDATE-STATUS "E" WHEN ERROR ON CONTENT FOR F6.
          05 S7 PIC X VALIDATE-STATUS "E" WHEN ERROR ON CONTENT FOR F7.
       PROCEDURE DIVISION.
           MOVE "12A" TO F1
           MOVE "A1C" TO F2
           MOVE "abC" TO F3
           MOVE "ABc" TO F4
           MOVE "102" TO F5
           MOVE "ABC" TO F6
           MOVE "XYZ" TO F7
           MOVE ALL "-" TO S
           VALIDATE REC
           DISPLAY "[" S "]"
           MOVE "123" TO F1
           MOVE "A C" TO F2
           MOVE "ab " TO F3
           MOVE "AB " TO F4
           MOVE "101" TO F5
           MOVE "ABC" TO F6
           MOVE "1AF" TO F7
           MOVE ALL "-" TO S
           VALIDATE REC
           DISPLAY "[" S "]"
           STOP RUN.
