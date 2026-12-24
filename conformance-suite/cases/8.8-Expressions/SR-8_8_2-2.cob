      *>--- conformance-case
      *> id: SR-8_8_2-2
      *> rules: [SR-8.8.2-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.8.2 SR2: an expression whose preceding operator is a
      *> shift ends with ")" or an integer operand, here a literal
      *> (line 1), ")" (line 3) and an integer item (line 4). Any other
      *> expression ends with ")" (line 6), an identifier of a boolean
      *> item (line 2) or a boolean literal (line 5). B1 is 0011 and B3
      *> is 1000.
      *> Fails if one of these endings is refused or its operand is not
      *> used.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLSHFT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1(4) VALUE B"0011".
       01 B3 PIC 1(4) VALUE B"1000".
       01 B2 PIC 1(4).
       01 N PIC 9 VALUE 3.
       01 RX PIC X(4).
       PROCEDURE DIVISION.
           COMPUTE B2 = B1 B-SHIFT-L 1
           MOVE B2 TO RX
           DISPLAY RX
           COMPUTE B2 = B1 B-OR B3
           MOVE B2 TO RX
           DISPLAY RX
           COMPUTE B2 = (B1 B-SHIFT-L 2)
           MOVE B2 TO RX
           DISPLAY RX
           COMPUTE B2 = B1 B-SHIFT-L N
           MOVE B2 TO RX
           DISPLAY RX
           COMPUTE B2 = B3 B-OR B"0100"
           MOVE B2 TO RX
           DISPLAY RX
           COMPUTE B2 = B3 B-OR (B1 B-AND B"0001")
           MOVE B2 TO RX
           DISPLAY RX
           STOP RUN.
