*>--- conformance-case
*> id: ord_max_min_program_collating_sequence
*> rules: [RV-15.71.4-2, RV-15.72.4-2, RV-15.71.4-3, 2002-RV-15.58.3-2, 2002-RV-15.59.3-2,
*>    2002-RV-15.58.3-3]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
      *> §2023:15.71.4 RV2 / §2023:15.72.4 RV2: the comparisons "are made according to the rules for simple conditions", so by the program
      *> collating sequence, the shorter operand extended with spaces. Both sequences run from "Z" down to "A": "B" is the
      *> greatest of Z M B and "Z" the least. Equal after extension: the leftmost (r3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDPCS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X PROGRAM COLLATING SEQUENCE IS RA RN.
       SPECIAL-NAMES.
           ALPHABET RA IS "Z" THROUGH "A"
           ALPHABET RN FOR NATIONAL IS N"Z" THROUGH N"A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC 9.
       01 R PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION ORD-MAX("Z" "M" "B") TO T MOVE T TO R
           DISPLAY R
           MOVE FUNCTION ORD-MIN("B" "M" "Z") TO T MOVE T TO R
           DISPLAY R
           MOVE FUNCTION ORD-MAX(N"Z" N"M" N"B") TO T MOVE T TO R
           DISPLAY R
           MOVE FUNCTION ORD-MIN(N"B" N"M" N"Z") TO T MOVE T TO R
           DISPLAY R
           MOVE FUNCTION ORD-MAX("Z" "BB " "BB") TO T MOVE T TO R
           DISPLAY R
           STOP RUN.
