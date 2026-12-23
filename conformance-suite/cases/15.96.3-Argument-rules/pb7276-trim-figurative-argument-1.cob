*>--- conformance-case
*> id: pb7276-trim-figurative-argument-1
*> rules: [AR-15.96.3-1, 2014-AR-15.89.2-1]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB7276. ISO 15.96.3 AR1 (2014: 15.89.2 AR1): argument-1 "shall be a data item". A figurative
      *> constant is a literal form (8.3.3.6), not a data item, so FUNCTION TRIM(SPACES) is refused at 2014 and
      *> 2023. The control is pb7276_trim_data_item_argument_1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7276TRIMFIG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(6).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION TRIM(SPACES) TO R
           DISPLAY "[" R "]"
           STOP RUN.
