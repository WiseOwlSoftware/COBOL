*>--- conformance-case
*> id: pb399-pointer-relation-category-mix-control
*> rules: [SR-8.8.4.2.3-5, 2014-SR-8.8.4.1.1-10,
*>    2014-SR-8.8.4.1.1.2-5, 2002-SR-8.8.4.1.1.2-5,
*>    2002-SR-8.8.4.1.1-10]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> pb399-pointer-relation-category-mix:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB399PCAT-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-P  USAGE POINTER.
01 WS-PP USAGE PROGRAM-POINTER.
01 WS-Q  USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN.
    IF WS-P = WS-Q
               DISPLAY "CAT-EQ"
           END-IF.
           STOP RUN.
