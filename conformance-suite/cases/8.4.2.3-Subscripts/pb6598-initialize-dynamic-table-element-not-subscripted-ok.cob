*>--- conformance-case
*> id: pb6598-initialize-dynamic-table-element-not-subscripted-ok
*> rules: [SR-8.4.2.3.3-5, SR-8.5.1.9.2-p1, 2014-SR-8.4.1.2.2-5,
*>    2014-SR-8.5.1.6.3.1-p1]
*> accept: {from: 2014}
*> requires: [A.4.4]
*> source-format: free
*>---
*> The control of
*> pb6598-initialize-dynamic-table-element-not-subscripted: the
*> element has its subscript, and INITIALIZE gives it spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6598NSC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TABLE.
          05 WS-ROW OCCURS DYNAMIC CAPACITY IN WS-CAP FROM 2.
             10 WS-NAME PIC X(3) VALUE "XYZ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABC" TO WS-NAME (1) WS-NAME (2).
           INITIALIZE WS-ROW (2).
           DISPLAY "[" WS-NAME (1) "][" WS-NAME (2) "]".
           STOP RUN.
