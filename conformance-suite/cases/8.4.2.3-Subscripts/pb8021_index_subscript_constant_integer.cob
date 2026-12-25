*>--- conformance-case
*> id: pb8021_index_subscript_constant_integer
*> rules: [FMT-8.4.2.3.2, GR-8.4.2.3.4-1, SR-13.10.3-2, GR-13.10.4-1, 2002-FMT-8.4.1.2.1, 2014-FMT-8.4.1.2.1,
*>    2002-GR-8.4.1.2.3-1, 2014-GR-8.4.1.2.3-1, 2002-SR-13.9.2-2, 2014-SR-13.10.2-2, GR-8.4.1-p1,
*>    SR-8.4.2.3.3-2, 2002-SR-13.16.61.2-11, 2014-SR-13.18.63.2-12,
*>    SR-13.18.63.3-13, 2002-SR-8.4.1.2.2-2, 2014-SR-8.4.1.2.2-2,
*>    2002-GR-13.9.3-1, 2014-GR-13.10.3-1, 2002-GR-8.4-p1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The third form of a subscript is index-name-1 [ { + | - } integer-1 ] (§2023:8.4.2.3.2; §2014:8.4.1.2.1;
*> §2002:8.4.1.2.1); integer-1 "refers to a fixed-point integer literal" (§2023:5.5 SR1), and "constant-name-1 may be
*> used anywhere that a format specifies a literal of the class and category of constant-name-1" (§2023:13.10.3 SR2;
*> §2014:13.10.2 SR2; §2002:13.9.2 SR2). With IX = 1: IX + K1 is 2 (B), IX + K2 is 3 (C); with IX = 3: IX - K2 is 1
*> (A), and the condition-name IS-B of T (IX - K1), occurrence 2, is true.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8021A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K1 CONSTANT AS 1.
       01 K2 CONSTANT AS 2.
       01 TB VALUE "ABC".
          05 T PIC X OCCURS 3 TIMES INDEXED BY IX.
             88 IS-B VALUE "B".
       PROCEDURE DIVISION.
           SET IX TO 1
           DISPLAY T (IX + K1)
           DISPLAY T (IX + K2)
           SET IX TO 3
           DISPLAY T (IX - K2)
           IF IS-B (IX - K1) DISPLAY "IS-B" END-IF
           STOP RUN.
