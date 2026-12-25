      *>--- conformance-case
      *> id: same_as_item_two_levels_below_a_usage_clause
      *> rules: [2002-GR-13.16.47.3-3, 2014-GR-13.18.49.3-3,
      *>    GR-13.18.49.4-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.49.4 GR3: "If an alphanumeric group item or
      *> strongly-typed group item to which data-name-1 is subordinate
      *> contains a USAGE clause, the effect is as though that USAGE clause
      *> had been specified for the subject of the entry."
      *> U has the USAGE clause, U1 below it has none, and U2 is data-name-1.
      *> V is a bit item as K is, eight positions in one byte; the same item
      *> of usage display would have eight bytes. Fails if only the parent
      *> of data-name-1 gives its USAGE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEUSG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  U USAGE BIT.
           05  U1.
               10  U2 PIC 1(8).
       01  V SAME AS U2.
       01  K PIC 1(8) USAGE BIT.
       01  X PIC 1(8) USAGE DISPLAY.
       PROCEDURE DIVISION.
       MAIN-P.
           IF FUNCTION BYTE-LENGTH (V) = FUNCTION BYTE-LENGTH (K)
               DISPLAY "V AS K"
           ELSE
               DISPLAY "V NOT AS K"
           END-IF
           IF FUNCTION BYTE-LENGTH (V) = FUNCTION BYTE-LENGTH (X)
               DISPLAY "V AS X"
           ELSE
               DISPLAY "V NOT AS X"
           END-IF
           STOP RUN.
