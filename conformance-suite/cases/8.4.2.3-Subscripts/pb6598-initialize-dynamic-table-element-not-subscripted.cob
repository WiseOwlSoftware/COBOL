*>--- conformance-case
*> id: pb6598-initialize-dynamic-table-element-not-subscripted
*> rules: [SR-8.4.2.3.3-5, SR-8.5.1.9.2-p1, 2014-SR-8.4.1.2.2-5,
*>    2014-SR-8.5.1.6.3.1-p1]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: pb6598-initialize-dynamic-table-element-not-subscripted-ok
*> requires: [A.4.4]
*> source-format: free
*>---
*> ISO 1989:2023 §2023:8.4.2.3.3 SR5: "Each table element reference shall be subscripted except when such reference
*> appears" - as a SEARCH subject, in a REDEFINES clause, in an OCCURS KEY IS phrase, in a SORT key or table
*> subject, in a screen FROM/TO/USING clause, or as a SUM addend. INITIALIZE's identifier-1 is none of them, and an
*> OCCURS DYNAMIC entry is a table element like an OCCURS integer entry. §2023:14.9.20.4 GR10 ("When a group
*> containing a dynamic-capacity table is initialized") initializes the whole table through a GROUP that contains
*> it; it admits no unsubscripted reference to the element. The compiler admitted `INITIALIZE WS-ROW` for a
*> dynamic-capacity table alone, while the same reference in a MOVE, and the fixed-table INITIALIZE, drew
*> COBOL2270 (kb/Work PB6598). OCCURS DYNAMIC is a 2014 introduction.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6598NS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TABLE.
          05 WS-ROW OCCURS DYNAMIC CAPACITY IN WS-CAP FROM 2.
             10 WS-NAME PIC X(3) VALUE "XYZ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           INITIALIZE WS-ROW. *> <<
           STOP RUN.
