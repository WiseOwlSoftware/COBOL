*>--- conformance-case
*> id: pb7276_trim_data_item_argument_1
*> rules: [AR-15.96.3-1, RV-15.96.4-3, 2014-RV-15.89.3-3,
*>    2014-AR-15.89.2-1]
*> accept: {from: 2014}
*> source-format: free
*>---
      *> kb/Work PB7276. ISO 15.96.3 AR1 (2014: 15.89.2 AR1): argument-1 "shall be a data item of class
      *> alphabetic, alphanumeric, or national". Each form below is a data item and is accepted:
      *>   ITEM  an elementary alphanumeric item.
      *>   REFM  a reference-modified item: "Reference modification creates a unique data item" (8.4.3.3.4 GR5).
      *>   FUNC  a function-identifier: it "references a temporary data item" (8.4.3.2.4 GR1).
      *> RV3 (2014: 15.89.3 RV3): no LEADING or TRAILING deletes the leading and trailing spaces. X holds "  AB  ",
      *> so ITEM is "AB"; X(2:4) is " AB " and REFM is "AB"; UPPER-CASE(L) is "  CD  " and FUNC is "CD". R is
      *> PIC X(6), so each value is padded to six positions on the right.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7276TRIMITEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(6) VALUE "  AB  ".
       01 L PIC X(6) VALUE "  cd  ".
       01 R PIC X(6).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION TRIM(X) TO R
           DISPLAY "ITEM=[" R "]"
           MOVE FUNCTION TRIM(X(2:4)) TO R
           DISPLAY "REFM=[" R "]"
           MOVE FUNCTION TRIM(FUNCTION UPPER-CASE(L)) TO R
           DISPLAY "FUNC=[" R "]"
           STOP RUN.
