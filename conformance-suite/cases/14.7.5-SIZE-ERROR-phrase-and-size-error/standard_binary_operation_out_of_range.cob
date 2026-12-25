      *>--- conformance-case
      *> id: standard_binary_operation_out_of_range
      *> rules: [GR-14.7.5-L3.3, 2014-GR-14.7.4-L3.3]
      *> accept: {from: 2014}
      *> requires: [A.3-1, A.3-2, A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:14.7.4 GRL3.3 and §2023:14.7.5: an operation on "a
      *> standard intermediate data item of the form corresponding to
      *> the mode of arithmetic currently in effect" whose value would
      *> be farther from zero or nearer to zero than that item allows
      *> sets EC-SIZE-OVERFLOW or EC-SIZE-UNDERFLOW to exist.
      *> The mode is STANDARD-BINARY. The largest value of its
      *> intermediate data item is about 1.19E+4932 and the smallest
      *> nonzero one about 6.5E-4966 (§2014:8.8.1.4.1).
      *> The first product, 1.0E+4900, is in the range; the second,
      *> 1.0E+5000, and the third, 1.0E-5000, are not, though a
      *> standard-decimal intermediate data item could hold them. After
      *> each of these the declarative runs and E keeps 7.
      *> Fails if the operations are tested against the limits of
      *> standard-decimal arithmetic, or not at all.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1031SBR.
       OPTIONS.
           ARITHMETIC IS STANDARD-BINARY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC +9.9E+9999.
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
           MOVE 7 TO E
           DISPLAY "IN THE RANGE"
           COMPUTE E ROUNDED = 1.0E+4000 * 1.0E+900
           DISPLAY E
           MOVE 7 TO E
           DISPLAY "ABOVE THE RANGE"
           COMPUTE E = 1.0E+4000 * 1.0E+1000
           DISPLAY E
           MOVE 7 TO E
           DISPLAY "BELOW THE RANGE"
           COMPUTE E = 1.0E-4000 * 1.0E-1000
           DISPLAY E
           STOP RUN.
