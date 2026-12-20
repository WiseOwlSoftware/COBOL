*>--- conformance-case
*> id: pb6662_binary_capacity_subscript_past_long
*> rules: [GR-8.4.2.3.4-2]
*> accept: {from: 2023}
*> requires: [A.4.12]
*> source-format: free
*> portable: unverified
*>---
      *> ISO §2023:8.4.2.3.4 GR2: "The value of a subscript shall be a positive integer. … If the value of the
      *> subscript is not a positive integer or is less than one or is greater than the highest permissible
      *> occurrence number, the EC-BOUND-SUBSCRIPT exception condition is set to exist."
      *>
      *> A, B, C and D are PIC 9(5) COMP-5: a 4-byte unsigned container owns its whole range (to 4294967295), so
      *> 2147483648 is a legal value though it exceeds the PICTURE's five digits. The subscript A * B * C + D is
      *> 2**31 * 2**31 * 4 + 5 = 2**64 + 5 = 18446744073709551621, past a 64-bit long, whose wrap would give 5 and
      *> address T(5), inside the 8 occurrences, with no condition. The value is the expression's value, far past those 8, so the
      *> condition exists and the declarative runs. Fails when the bound of a COMP-5 read is its PICTURE's digits.
      >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6662SUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 T PIC 9(2) OCCURS 8 TIMES.
       01 A PIC 9(5) COMP-5 VALUE 2147483648.
       01 B PIC 9(5) COMP-5 VALUE 2147483648.
       01 C PIC 9(5) COMP-5 VALUE 4.
       01 D PIC 9(5) COMP-5 VALUE 5.
       01 R  PIC 9(2) VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE T (A * B * C + D) TO R.
           DISPLAY "AFTER".
           STOP RUN.
