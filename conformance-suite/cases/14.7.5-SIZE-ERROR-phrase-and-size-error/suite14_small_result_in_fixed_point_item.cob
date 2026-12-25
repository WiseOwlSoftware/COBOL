      *>--- conformance-case
      *> id: suite14_small_result_in_fixed_point_item
      *> rules: [GR-14.7.5-4, 2014-GR-14.7.4-L3.5, 2014-GR-14.7.4-4]
      *> accept: {from: 2014}
      *> requires: [A.3-3]
      *> source-format: fixed
      *>---
      *> NOT PORTABLE AT 2014: whether the test of §2014:14.7.4 GR5 comes
      *>    before the truncation is a reading (D-FLOAT-UNDERFLOW of the
      *>    conformance statement of WiseOwl COBOL).
      *> §2023:14.7.5 GR4: "if the nonzero result of an arithmetic
      *> statement after radix point alignment and any applicable
      *> rounding specifications is nearer to zero than permitted for
      *> the associated resultant data item"
      *> The result 0.004 becomes zero when it is aligned to the two
      *> decimal places of the resultant. Zero is a value the item
      *> permits, so there is no size error condition, with or without
      *> the SIZE ERROR phrase, and zero is stored. A compiler that
      *> tests the result before the alignment and truncation reports
      *> the size error.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W188Q5S8.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9V99 VALUE 7.
       01 E PIC 9.99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       D-P.
           DISPLAY "EC-SIZE".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           COMPUTE R = 0.04 / 10
               ON SIZE ERROR DISPLAY "SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "STORED"
           END-COMPUTE
           MOVE R TO E
           DISPLAY E
           MOVE 7 TO R
           COMPUTE R = 0.04 / 10
           MOVE R TO E
           DISPLAY E
           STOP RUN.
