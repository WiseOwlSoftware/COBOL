*>--- conformance-case
*> id: pb7276-trim-literal-argument-1
*> rules: [AR-15.96.3-1, 2014-AR-15.89.2-1]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB7276. ISO 15.96.3 AR1: "Argument-1 shall be a data item of class alphabetic, alphanumeric, or
      *> national." (2014: 15.89.2 AR1, the same words.) TRIM's rule names a DATA ITEM, where its class-worded
      *> siblings (UPPER-CASE 15.97.3 AR1, LOWER-CASE, REVERSE) admit any argument of the class, a literal included
      *> (15.3 type 2). A literal is not a data item, so the one violation below is refused at 2014 and 2023, the
      *> editions that define TRIM. The control is pb7276_trim_data_item_argument_1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7276TRIMLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(6).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION TRIM("  AB  ") TO R
           DISPLAY "[" R "]"
           STOP RUN.
