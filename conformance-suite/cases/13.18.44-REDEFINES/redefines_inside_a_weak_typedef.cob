*>--- conformance-case
*> id: redefines_inside_a_weak_typedef
*> rules: [SR-13.18.44.3-14, 2014-SR-13.18.44.2-14,
*>    2002-SR-13.16.42.2-14]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:13.18.44.3 SR14: "Data-name-2 shall not be of class
*> object, message-tag, or pointer, a strongly-typed group item,
*> or an item subordinate to a strongly-typed group item."
*> The control of pb1282-redefines-in-strong-typedef: the same
*> program with the violation removed (the type declaration is
*> weak).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C056.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 STRT IS TYPEDEF.
          05 SA PIC X(4) VALUE "abcd".
          05 SB REDEFINES SA PIC X(2).
       01 S1 TYPE STRT.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "SA=" SA IN S1 " SB=" SB IN S1.
           STOP RUN.
