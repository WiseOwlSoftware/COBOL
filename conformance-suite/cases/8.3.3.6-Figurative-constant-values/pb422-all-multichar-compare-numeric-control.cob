*>--- conformance-case
*> id: pb422-all-multichar-compare-numeric-control
*> rules: [SR-8.3.3.6.3-3, 2014-SR-8.3.1.2.5.2-3,
*>    2002-SR-8.3.1.2.5.2-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb422-all-multichar-compare-numeric: the literal of the
*> comparison has the length one, so it may be associated with the
*> numeric-edited item (§2023:8.3.3.6.3 SR3). ALL "5" has the size of NED,
*> 555, and NED holds 555.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB422NCC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NED PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE 555 TO NED
           IF NED = ALL "5"
               DISPLAY "EQ"
           ELSE
               DISPLAY "NE"
           END-IF
           STOP RUN.
