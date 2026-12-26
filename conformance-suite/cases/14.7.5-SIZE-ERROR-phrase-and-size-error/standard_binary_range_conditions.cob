      *>--- conformance-case
      *> id: standard_binary_range_conditions
      *> rules: [GR-14.7.5-L3.3, 2014-GR-14.7.4-L3.3]
      *> accept: {from: 2014}
      *> requires: [A.3-2, A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.7.5 (§2014:14.7.4): when "an arithmetic operation on
      *> an intermediate data item of the form corresponding to the
      *> mode of arithmetic currently in effect" leaves the range of
      *> that item, "the applicable EC-SIZE exception condition,
      *> either EC-SIZE-OVERFLOW or EC-SIZE-UNDERFLOW, is set to
      *> exist". The mode is STANDARD-BINARY here; the program is that
      *> of suite14_standard_decimal_range_conditions.
      *> "Exception conditions encountered shall also be the same as
      *> those that would be encountered had the operands been in
      *> binary128 format" (§2023:8.8.1.4.2), whose range is about
      *> 10 ** -4965 to 10 ** 4932: 10 ** 8000 is above it and
      *> 10 ** -8000 below it, and 10 ** 4000 is in it. Without a
      *> SIZE ERROR phrase the declarative runs and the resultant
      *> keeps 7. 10 ** 4000 / 10 ** 4000 gives 1. 10 ** 4000 * 0 is
      *> zero and no underflow. A compiler that checks the range of
      *> the standard-decimal form only displays no exception-name.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STBINRNG.
       OPTIONS.
           ARITHMETIC IS STANDARD-BINARY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(4) VALUE 7.
       01 E PIC 9(4)/.
       01 T PIC 9(4) VALUE 4000.
       01 Z PIC 9 VALUE 0.
       01 ST PIC X(31).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       D-P.
           MOVE FUNCTION EXCEPTION-STATUS TO ST
           DISPLAY ST
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           COMPUTE R = 10 ** T * 10 ** T / 10 ** T / 10 ** T
               NOT ON SIZE ERROR DISPLAY "NOT SIZE ERROR"
           END-COMPUTE
           COMPUTE R = 1 / 10 ** T / 10 ** T * 10 ** T
               NOT ON SIZE ERROR DISPLAY "NOT SIZE ERROR"
           END-COMPUTE
           MOVE R TO E
           DISPLAY E
           COMPUTE R = 10 ** T / 10 ** T
           MOVE R TO E
           DISPLAY E
           COMPUTE R = 10 ** T * Z
           MOVE R TO E
           DISPLAY E
           STOP RUN.
