*>--- conformance-case
*> id: pb4635_parenthesized_boolean_argument
*> rules: [AR-15.3-3, AR-15.45.3-1, 2014-SR-8.3.2-4, SR-8.3.5-4,
*>    2014-AR-15.3-3, RV-15.45.4-1]
*> accept: {from: 2014}
*> source-format: free
*>---
      *> kb/Work PB4635 review R2-1. ISO §2023:8.4.3.2.3 SR8: "Argument-1 shall be an identifier, a literal, a boolean expression, or an
      *> arithmetic expression" (cite.py --check OK), and §2023:8.8.2 lists "a boolean expression enclosed in parentheses" among the
      *> boolean expressions (cite.py --check OK). So a class-boolean item written in grouping parentheses is a boolean expression, and
      *> §2023:15.45.3 AR1 ("Argument-1 shall be of class boolean.", cite.py --check OK) admits it exactly as it admits the bare item. The
      *> same written shape is also an arithmetic expression (§2023:8.8.1.1), whose operands must be numeric, which is why a parenthesized
      *> ALPHANUMERIC item is refused (pb4635-abs-parenthesized-alphanumeric) while a parenthesized BOOLEAN one is not.
      *>
      *> EXPECTED VALUES are the bit strings read as unsigned binary integers (§2023:15.45.4): BB = B"1010" is 10; BT = B"0110" is 6; the
      *> first occurrence of BE = B"0011" is 3; BOOLEAN-OF-INTEGER(2 4) is the 4-bit string 0010, 2; B"1001" is 9.
      *> The positions that take a data item or a literal and no boolean expression refuse the parenthesized item: LENGTH
      *> (pb4635-length-parenthesized-boolean-item) and CONCAT (§2023:15.18.3 AR1 "data items or literals", kb/Work PB4711;
      *> pb4711-concat-parenthesized-boolean-item). This program once asserted CONCAT((BB) "A") = 1010A; PB4711 overturned it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4635PARENBOOL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BB PIC 1(4) VALUE B"1010".
       01 BT PIC 1(4) USAGE BIT VALUE B"0110".
       01 BTAB.
          05 BE PIC 1(4) OCCURS 2 VALUE B"0011".
       01 R PIC 9(6).
01  R-E PIC ZZZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION INTEGER-OF-BOOLEAN(BB)
           MOVE R TO R-E
           DISPLAY "BARE=" R-E
           COMPUTE R = FUNCTION INTEGER-OF-BOOLEAN((BB))
           MOVE R TO R-E
           DISPLAY "ITEM=" R-E
           COMPUTE R = FUNCTION INTEGER-OF-BOOLEAN(((BB)))
           MOVE R TO R-E
           DISPLAY "NESTED=" R-E
           COMPUTE R = FUNCTION INTEGER-OF-BOOLEAN((BT))
           MOVE R TO R-E
           DISPLAY "BIT=" R-E
           COMPUTE R = FUNCTION INTEGER-OF-BOOLEAN((BE(1)))
           MOVE R TO R-E
           DISPLAY "SUBSCRIPTED=" R-E
           COMPUTE R = FUNCTION INTEGER-OF-BOOLEAN
               ((FUNCTION BOOLEAN-OF-INTEGER(2 4)))
           MOVE R TO R-E
           DISPLAY "FUNCTION=" R-E
           COMPUTE R = FUNCTION INTEGER-OF-BOOLEAN((B"1001"))
           MOVE R TO R-E
           DISPLAY "LITERAL=" R-E
           COMPUTE R = FUNCTION INTEGER-OF-BOOLEAN((BB) B-AND BB)
           MOVE R TO R-E
           DISPLAY "AND=" R-E
           STOP RUN.
       END PROGRAM PB4635PARENBOOL.
