*>--- conformance-case
*> id: pb4536_initialize_table_keeps_filler
*> rules: [GR-14.9.20.4-5, 2014-GR-14.9.19.3-5]
*> accept: {from: 2014}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB4536, PB4613. Fails on the fault that record is of: INITIALIZE of a table without WITH FILLER copies the first
*> occurrence's FILLER bytes over later occurrences.
*> §2023:14.9.20.4 5) a) 2. excludes FILLER items from the receiving operands: "If the FILLER phrase is not specified,
*> elementary data items with an explicit or implicit FILLER clause." §2023:14.9.20.4 5) b) 2. makes each occurrence of a
*> table element a separate possible receiving operand: "If the elementary data item is a table element, each occurrence of
*> the elementary data item is a possible receiving-operand." Only CELL of each occurrence is set (to zero, its category's
*> default); every FILLER keeps its content. its only INITIALIZE row is the new 2023 OPTIONS clause).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4536FN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T.
   05 ROW OCCURS 3 TIMES.
      10 FILLER PIC X VALUE "[".
      10 CELL   PIC 9 VALUE 0.
      10 FILLER PIC X VALUE "]".
PROCEDURE DIVISION.
    MOVE "x" TO ROW (2)
    DISPLAY "BEFORE [" T "]"
    INITIALIZE T
    DISPLAY "AFTER  [" T "]"
    MOVE ALL "y" TO T
    INITIALIZE T
    DISPLAY "ALLY   [" T "]"
    STOP RUN.
