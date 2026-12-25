      *>--- conformance-case
      *> id: suite14_standard_compare_order_table
      *> rules: [GR-12.3.7.4-17, SR-12.3.7.3-10, AR-15.85.3-5,
      *>    RV-15.85.4-1, RV-15.85.4-4, RV-15.85.4-6, RV-15.85.4-7,
      *>    2014-GR-12.3.6.3-17, 2014-SR-12.3.6.2-10, 2014-AR-15.79.2-5,
      *>    2014-RV-15.79.3-1, 2014-RV-15.79.3-4, 2014-RV-15.79.3-6,
      *>    2014-RV-15.79.3-7, 2002-GR-12.2.6.3-17, 2002-SR-12.2.6.2-10,
      *>    2002-AR-15.69.2-4, FMT-12.3.7.2, 2014-FMT-12.3.6.1,
      *>    AR-15.3-12, 2002-RV-15.69.3-6, 2014-AR-15.3-11]
      *> accept: {from: 2002}
      *> requires: [A.3-25, A.4.9]
      *> source-format: fixed
      *>---
      *> The ORDER TABLE clause names an ordering table
      *> (§2014:12.3.6.3 GR17) and STANDARD-COMPARE reads it
      *> (§2014:15.79.3). What order the table gives is its own, so the
      *> program shows what holds in each one: "trailing spaces are
      *> truncated from the operands except that an operand consisting
      *> of all spaces is truncated to a single space" (RV4), so AB
      *> equals AB with spaces and spaces equal one space; the
      *> returned value is =, < or >, and < one way is > the other
      *> (RV6); its length is 1 (RV7). That the table is the one
      *> literal-9 identifies is not shown: the literal and so the
      *> table are the implementor's, and no line that holds in every
      *> table can tell one from another.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PLORDER.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ORDER TABLE OT IS SUITE-ORDER-TABLE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AB PIC XX VALUE "AB".
       01 AB-LONG PIC X(6) VALUE "AB".
       01 BLANKS PIC X(6) VALUE SPACE.
       01 R1 PIC X.
       01 R2 PIC X.
       01 L PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION STANDARD-COMPARE(AB AB-LONG OT) TO R1
           DISPLAY R1
           MOVE FUNCTION STANDARD-COMPARE(BLANKS " " OT) TO R1
           DISPLAY R1
           MOVE FUNCTION STANDARD-COMPARE("A" "B" OT) TO R1
           MOVE FUNCTION STANDARD-COMPARE("B" "A" OT) TO R2
           IF (R1 = "<" AND R2 = ">") OR (R1 = ">" AND R2 = "<")
              OR (R1 = "=" AND R2 = "=")
               DISPLAY "ONE ORDER"
           ELSE
               DISPLAY "NO ORDER"
           END-IF
           MOVE FUNCTION LENGTH
               (FUNCTION STANDARD-COMPARE("A" "B" OT)) TO L
           DISPLAY L
           STOP RUN.
