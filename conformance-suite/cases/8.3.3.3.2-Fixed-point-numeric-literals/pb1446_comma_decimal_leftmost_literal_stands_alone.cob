*>--- conformance-case
*> id: pb1446_comma_decimal_leftmost_literal_stands_alone
*> rules: [SR-8.3.3.3.2-3, GR-8.3.3.3.2-4]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
      *> PB1446 - ISO 8.3.3.3.2 / 8.3.5: under DECIMAL-POINT IS COMMA a leftmost-comma
      *>   literal is its own character-string: `,5` is 0.5 and `1 + ,5` is 1.5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1446P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R1 PIC 9V9 VALUE ZERO.
       01  R2 PIC 9V9 VALUE ZERO.
       01  R3 PIC 9V9 VALUE ZERO.
01  R1-E PIC Z9,9.
01  R2-E PIC Z9,9.
01  R3-E PIC Z9,9.
       PROCEDURE DIVISION.
           MOVE 1,5 TO R1
           MOVE ,5 TO R2
           COMPUTE R3 = 1 + ,5
           MOVE R1 TO R1-E
           MOVE R2 TO R2-E
           MOVE R3 TO R3-E
           DISPLAY R1-E " " R2-E " " R3-E
           STOP RUN.
