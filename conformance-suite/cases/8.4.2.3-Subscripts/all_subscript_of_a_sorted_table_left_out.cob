*>--- conformance-case
*> id: all_subscript_of_a_sorted_table_left_out
*> rules: [SR-8.4.2.3.3-6, 2014-SR-8.4.1.2.2-6, SR-8.4.2.3.3-5]
*> accept: {from: 2014}
*> source-format: free
*>---
*> §2023:8.4.2.3.3 SR6, §2014:8.4.1.2.2 SR6: ALL as the rightmost or only subscript of the table of a SORT statement "is
*> equivalent to omitting the rightmost or only subscript in this context."
*> M holds two rows, cab and fed, and T the elements 3, 1 and 2. Each table is sorted twice from the same content, with ALL
*> left out and with ALL written: SORT E(2) and SORT E(2 ALL) order the second row alone, cabdef; SORT K and SORT K(ALL) give
*> 123.
*> Fails if the statement without ALL is refused, or sorts other elements than the one with it.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23R8SA.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER.
    PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
SPECIAL-NAMES.
    ALPHABET ISO-SEQ IS STANDARD-1.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 M.
   05 R OCCURS 2.
      10 E PIC X OCCURS 3.
01 T.
   05 K PIC X OCCURS 3.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "cabfed" TO M
    SORT E(2) ASCENDING KEY E
    DISPLAY "LEFT OUT " M
    MOVE "cabfed" TO M
    SORT E(2 ALL) ASCENDING KEY E
    DISPLAY "WRITTEN  " M
    MOVE "312" TO T
    SORT K ASCENDING KEY K
    DISPLAY "LEFT OUT " T
    MOVE "312" TO T
    SORT K(ALL) ASCENDING KEY K
    DISPLAY "WRITTEN  " T
    STOP RUN.
