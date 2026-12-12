      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb3570_floating_literal_group_move
      *> rules: [GR-14.9.25.4-4, GR-14.9.25.4-6]
      *> accept: [2014, 2023]
      *> portable: unverified
      *>---
      *> Accepted from 2014 (kb/Work PB5613): a literal here has a significand of more than 31 digits or an exponent of four
      *> digits, which §2002:8.3.1.2.2.2 refuses at 2002 (31 digits, a maximum of three exponent digits).
      *> kb/Work PB3570 (branch review R1-1), docs/CONFORMANCE.md D-B4: A FLOATING-POINT
      *> LITERAL SENT TO A GROUP STORES THE DIGITS OF ITS SIGNIFICAND AS WRITTEN, never the
      *> digits of its scaled value and never the exponent. A MOVE to a group is 14.9.25.4 GR4's
      *> move:
      *>   cite.py --check 14.9.25.4 "except that there is no conversion of data from one form of internal representation to another"
      *>   -> OK  14.9.25.4 4)  (General rules)
      *> A literal has no internal representation to preserve, so the standard does not say what
      *> a literal sent to a group stores. The precedence for such latitude (CLAUDE.md rule 1)
      *> is ISO, then GnuCOBOL, whose literal data is the digits as written without the sign,
      *> the decimal point or the exponent (measured against cobc 3.2.0 by the branch reviewer:
      *> 1.5E+3 -> 15, 12.0E+2 -> 120, 0.5E-1 -> 05). The sign is not moved (GR6 a):
      *>   cite.py --check 14.9.25.4 "If the sending operand is described as being signed numeric, the operational sign is not moved"
      *>   -> OK  14.9.25.4 6)  (General rules)
      *> and the group aligns left with space fill (14.6.8.5):
      *>   cite.py --check 14.6.8.5 "aligned at the leftmost character position in the data item with space fill or truncation to the right"
      *>   -> OK  14.6.8.5  (General rules)
      *> EXPECTED OUTPUT (H is a group of one PIC X(6)); the value 0.05 is written three ways to
      *> show that the digits follow the NOTATION, as they do in GnuCOBOL, not the value:
      *>   F1  MOVE 1.5E+3 TO H    -> "15    "
      *>   F2  MOVE -1.5E+3 TO H   -> "15    " (the sign is dropped)
      *>   F3  MOVE 12.0E+2 TO H   -> "120   " (a written trailing zero is a digit)
      *>   F4  MOVE 0.5E-1 TO H    -> "05    " (the leading zero is a digit)
      *>   F5  MOVE 0.05 TO H      -> "005   "
      *>   F6  MOVE 5.0E-2 TO H    -> "50    "
      *>   F7  MOVE 1.0E+6144 TO H -> "10    " (no expansion of the exponent into 6145 characters)
      *> Before the fix F1 stored 1500, F3 1200, F4 5 and F7 a 6145-character C# literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3570FL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  H.
           05  H1             PIC X(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1.5E+3 TO H
           DISPLAY "F1 [" H1 "]"
           MOVE -1.5E+3 TO H
           DISPLAY "F2 [" H1 "]"
           MOVE 12.0E+2 TO H
           DISPLAY "F3 [" H1 "]"
           MOVE 0.5E-1 TO H
           DISPLAY "F4 [" H1 "]"
           MOVE 0.05 TO H
           DISPLAY "F5 [" H1 "]"
           MOVE 5.0E-2 TO H
           DISPLAY "F6 [" H1 "]"
           MOVE 1.0E+6144 TO H
           DISPLAY "F7 [" H1 "]"
           GOBACK.
       END PROGRAM PB3570FL.
      *>--- test
      *> id: pb3570_numeric_literal_group_move
      *> rules: [GR-14.9.25.4-4, GR-14.9.25.4-6]
      *> accept: [85, 2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB3570, docs/CONFORMANCE.md D-B4: A NUMERIC LITERAL SENT TO A GROUP STORES
      *> ITS DIGITS ONLY. Owner decision 2026-10-23 on a point of implementor latitude.
      *> A MOVE to a group is 14.9.25.4 GR4's move:
      *>   cite.py --check 14.9.25.4 "except that there is no conversion of data from one form of internal representation to another"
      *>   -> OK  14.9.25.4 4)  (General rules)
      *> It preserves a sender's internal representation, and a numeric literal has none, so the
      *> standard does not say what a literal sent to a group stores. The precedence for such
      *> latitude (CLAUDE.md rule 1) is ISO, then GnuCOBOL, whose literal data is the digits
      *> without the sign or the decimal point. An elementary alphanumeric receiver already
      *> drops the sign by GR6 a):
      *>   cite.py --check 14.9.25.4 "If the sending operand is described as being signed numeric, the operational sign is not moved"
      *>   -> OK  14.9.25.4 6)  (General rules)
      *> and aligns left with space fill or truncation to the right (14.6.8.5):
      *>   cite.py --check 14.6.8.5 "aligned at the leftmost character position in the data item with space fill or truncation to the right"
      *>   -> OK  14.6.8.5  (General rules)
      *> so the group move agrees with it. The determination: the characters sent are the digits
      *> of the literal's value, in the order written, with neither sign nor decimal point.
      *> EXPECTED OUTPUT, derived from that determination (G is a group of one PIC X(3); H a
      *> group of one PIC X(6); E a PIC X(3) item):
      *>   L1  MOVE -456 TO G     -> 456 (the sign is dropped)
      *>   L2  MOVE +456 TO G     -> 456
      *>   L3  MOVE 456 TO G      -> 456 (an unsigned literal is the control)
      *>   L4  MOVE -4.56 TO G    -> 456 (sign and decimal point dropped)
      *>   L5  MOVE -0.05 TO G    -> 005 (leading zeros are digits, kept)
      *>   L6  MOVE -15 TO G      -> "15 " (14.6.8.5: space fill to the right)
      *>   L7  MOVE -456789 TO G  -> 456 (truncation to the right)
      *>   L8  MOVE -456 TO H     -> "456   "
      *>   L9  MOVE -15 TO E      -> "15 " (the elementary receiver, the contrast: the same text)
      *> Before the fix L1 stored -45, L2 +45, L4 -4. and L6 -15.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3570LM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  G1             PIC X(3).
       01  H.
           05  H1             PIC X(6).
       01  E                  PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE -456 TO G
           DISPLAY "L1 [" G1 "]"
           MOVE +456 TO G
           DISPLAY "L2 [" G1 "]"
           MOVE 456 TO G
           DISPLAY "L3 [" G1 "]"
           MOVE -4.56 TO G
           DISPLAY "L4 [" G1 "]"
           MOVE -0.05 TO G
           DISPLAY "L5 [" G1 "]"
           MOVE -15 TO G
           DISPLAY "L6 [" G1 "]"
           MOVE -456789 TO G
           DISPLAY "L7 [" G1 "]"
           MOVE -456 TO H
           DISPLAY "L8 [" H1 "]"
           MOVE -15 TO E
           DISPLAY "L9 [" E "]"
           EXIT PROGRAM.
       END PROGRAM PB3570LM.
      *>--- test
      *> id: pb3613_numeric_function_group_move
      *> rules: [GR-14.9.25.4-4, GR-14.9.25.4-6]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB3613, docs/CONFORMANCE.md D-B4: A NUMERIC FUNCTION VALUE SENT TO A GROUP STORES
      *> ITS DIGITS ONLY, as a numeric literal does (PB3570). A MOVE to a group is 14.9.25.4 GR4's move:
      *>   cite.py --check 14.9.25.4 "except that there is no conversion of data from one form of internal representation to another"
      *>   -> OK  14.9.25.4 4)  (General rules)
      *> It preserves a sender's internal representation. A numeric function states none: 15.2 gives it
      *> "an operational sign" and no usage,
      *>   cite.py --check 15.2 "A numeric function has an operational sign."
      *>   -> OK  15.2 4)  (Types of functions)
      *> and 15.4.1 leaves a returned value's representation to the implementor under native arithmetic:
      *>   cite.py --check 15.4.1 "the characteristics and representation of the returned value are defined by the implementor"
      *>   -> OK  15.4.1  (Numeric and integer functions)
      *> So the owner's determination for the literal (2026-10-23, GnuCOBOL's literal data, D-B4) is the one
      *> for the value: the digits of the value, in order, with neither sign nor decimal point, the
      *> characters an elementary alphanumeric receiver takes by GR6 a):
      *>   cite.py --check 14.9.25.4 "If the sending operand is described as being signed numeric, the operational sign is not moved"
      *>   -> OK  14.9.25.4 6)  (General rules)
      *> The group then aligns left with space fill or truncation to the right (14.6.8.5):
      *>   cite.py --check 14.6.8.5 "aligned at the leftmost character position in the data item with space fill or truncation to the right"
      *>   -> OK  14.6.8.5  (General rules)
      *> A function the compiler folds (all-literal arguments) and the same call evaluated at run time
      *> send the same characters. N = -15, M = -1.5, Q = -456789, R = -0.05, G a group of one PIC X(6),
      *> H a group of one PIC X(3), E a PIC X(6) item.
      *> EXPECTED OUTPUT, derived from that determination:
      *>   F1  MOVE FUNCTION MIN(N 3) TO G   -> value -15   -> "15    "
      *>   F2  MOVE FUNCTION MIN(M 3) TO G   -> value -1.5  -> "15    " (the decimal point is not a digit)
      *>   F3  MOVE FUNCTION INTEGER(M) TO G -> value -2    -> "2     " (an integer function, its sign dropped)
      *>   F4  MOVE FUNCTION MAX(N 3) TO G   -> value 3     -> "3     " (an unsigned value is the control)
      *>   F5  MOVE FUNCTION MIN(-15 3) TO G -> folded, the same characters as F1 -> "15    "
      *>   F6  MOVE FUNCTION MIN(R 3) TO G   -> value -0.05 -> "005   " (leading zeros are digits, kept)
      *>   F7  MOVE FUNCTION MIN(Q 3) TO H   -> value -456789 -> "456" (truncation to the right)
      *>   F8  MOVE FUNCTION MIN(N 3) TO E   -> "15    " (the elementary receiver, the contrast: the same text)
      *> Before the fix F1 stored -15, F2 -1.5, F3 -2, F5 -15, F6 -0.05 and F7 -45.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3613FM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  G1             PIC X(6).
       01  H.
           05  H1             PIC X(3).
       01  E                  PIC X(6).
       01  N                  PIC S99 VALUE -15.
       01  M                  PIC S99V9 VALUE -1.5.
       01  Q                  PIC S9(6) VALUE -456789.
       01  R                  PIC S9V99 VALUE -0.05.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION MIN(N 3) TO G
           DISPLAY "F1 [" G1 "]"
           MOVE FUNCTION MIN(M 3) TO G
           DISPLAY "F2 [" G1 "]"
           MOVE FUNCTION INTEGER(M) TO G
           DISPLAY "F3 [" G1 "]"
           MOVE FUNCTION MAX(N 3) TO G
           DISPLAY "F4 [" G1 "]"
           MOVE FUNCTION MIN(-15 3) TO G
           DISPLAY "F5 [" G1 "]"
           MOVE FUNCTION MIN(R 3) TO G
           DISPLAY "F6 [" G1 "]"
           MOVE FUNCTION MIN(Q 3) TO H
           DISPLAY "F7 [" H1 "]"
           MOVE FUNCTION MIN(N 3) TO E
           DISPLAY "F8 [" E "]"
           GOBACK.
       END PROGRAM PB3613FM.
      *>--- test
      *> id: pb3613_numeric_function_group_move_comma
      *> rules: [GR-14.9.25.4-4, GR-14.9.25.4-6]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB3613, docs/CONFORMANCE.md D-B4: a numeric function value sent to a group stores its DIGITS
      *> ONLY, whichever character the program's DECIMAL-POINT clause makes the decimal separator
      *> (12.3.7.4 GR14 a: a literal's separator is the comma under DECIMAL-POINT IS COMMA, and the
      *> returned value's text is the literal form of the value):
      *>   cite.py --check 14.9.25.4 "except that there is no conversion of data from one form of internal representation to another"
      *>   -> OK  14.9.25.4 4)  (General rules)
      *> The separator, like the sign, is not a digit, so it is not sent (the same determination as
      *> pb3613_numeric_function_group_move, which is written with the period). M = -1,5; G is a group
      *> of one PIC X(6).
      *> EXPECTED OUTPUT, derived from that determination:
      *>   C1  MOVE FUNCTION MIN(M 3) TO G     -> value -1,5   -> "15    "
      *>   C2  MOVE FUNCTION MIN(M 3,5) TO G   -> value -1,5 (the least of -1,5 and 3,5) -> "15    "
      *>   C3  MOVE FUNCTION MAX(M 3,25) TO G  -> value 3,25   -> "325   " (the separator is dropped)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3613CM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  G1             PIC X(6).
       01  M                  PIC S99V9 VALUE -1,5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION MIN(M 3) TO G
           DISPLAY "C1 [" G1 "]"
           MOVE FUNCTION MIN(M 3,5) TO G
           DISPLAY "C2 [" G1 "]"
           MOVE FUNCTION MAX(M 3,25) TO G
           DISPLAY "C3 [" G1 "]"
           GOBACK.
       END PROGRAM PB3613CM.
      *>--- test
      *> id: pb5176_move_figurative_binary_receiver
      *> rules: [GR-14.9.25.4-6]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB5176, WiseOwl COBOL's determination for a figurative constant of category alphanumeric moved to a
      *> numeric item that is not usage DISPLAY (docs/CONFORMANCE.md section 3.10). The move is legal at COBOL-85
      *> (§1985:VI.6.19.4 GR3e and "data is moved as if the sending operand were described as an unsigned numeric
      *> integer" (§1985:VI.6.19.4 GR4), but the characters of LOW-VALUES, HIGH-VALUES, QUOTE or a nonnumeric ALL
      *> literal are no digits, so the value left in the receiver is undefined (§1985:VI.6.4.7). WiseOwl COBOL's value
      *> is the one the receiver's storage bytes hold when the fill characters are laid over them, read in the item's
      *> own byte form: LOW-VALUES are all zero bits, so zero, HIGH-VALUES all one bits, so minus one in a signed
      *> binary item, and ALL "AB" the bytes 41 42 hexadecimal, 16706, the raw value of the two bytes with no digit
      *> truncation. Before the determination the program compiled and stopped at run time with an unimplemented-feature exception.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5176B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C4 PIC S9(4) COMP VALUE 7.
       01  P3 PIC S9(5) COMP-3 VALUE 7.
       PROCEDURE DIVISION.
       P1.
           MOVE LOW-VALUES TO C4.
           DISPLAY "LOW " C4.
           MOVE HIGH-VALUES TO C4.
           DISPLAY "HIGH " C4.
           MOVE ALL "AB" TO C4.
           DISPLAY "AB " C4.
           MOVE LOW-VALUES TO P3.
           DISPLAY "PACKED " P3.
           EXIT PROGRAM.
       END PROGRAM PB5176B.
      *>--- test
      *> id: pb5187_p_scaled_image_compare
      *> rules: [GR-14.9.25.4-6]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5187. §2023:8.8.4.2.5: the integer operand of a comparison with an alphanumeric operand is moved to an
      *> item "of the same length in terms of character positions as the number of digits in the integer", and the move
      *> counts a P position as a zero (§2023:14.9.25.4 GR6a, so PIC 99PP holding 1200 compares as "1200". PP and QP are
      *> subordinate to groups moved as wholes, so they are image-carried items; the image holds the two stored digits
      *> alone, and the P zeros must be appended as for any other numeric item. A compiler that compares "12" prints
      *> PPN and QPN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5187P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05 PP  PIC 99PP VALUE 1200.
       01  Q.
           05 QP PIC 99PP VALUE 1200.
       01  T2  PIC XX.
       PROCEDURE DIVISION.
       P1.
           MOVE G TO T2.
           MOVE Q TO T2.
           IF PP = "1200" DISPLAY "PPY" ELSE DISPLAY "PPN".
           IF QP = "1200" DISPLAY "QPY" ELSE DISPLAY "QPN".
           GOBACK.
       END PROGRAM PB5187P.
      *>--- test
      *> id: pb5660-inline-invocation-move-object-2002
      *> rules: [SR-14.9.25.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5660. At --std 2002 the inline invocation of a method
      *> returning an ACTIVE-CLASS item is admitted (the ban is 2014's,
      *> kb/Work PB5598), but a MOVE operand shall not be of class
      *> object (§2002:14.8.24.2 SR1): both operands are refused under
      *> that rule, the sender named as the compiler temporary it is,
      *> never by its internal name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5660P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB5660C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE PB5660C.
       01 W   USAGE OBJECT REFERENCE PB5660C.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB5660C "NEW" RETURNING OBJ.
           MOVE OBJ :: "CLONEME" TO W.
           STOP RUN.
       END PROGRAM PB5660P.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB5660C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. CLONEME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-OBJ USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING LK-OBJ.
       MAIN.
           SET LK-OBJ TO SELF.
       END METHOD CLONEME.
       END OBJECT.
       END CLASS PB5660C.
      *>--- test
      *> id: pb5922-move-pointer-2002
      *> rules: [SR-14.9.25.3-1, SR-13.18.60.3-9]
      *> portable: unverified
      *>---
      *> kb/Work PB5922, review round 1 (R1-1). A MOVE operand shall
      *> not be of class pointer (§2002:14.8.24.2 SR1), and a
      *> data-pointer data item may be referenced explicitly only in
      *> the contexts §2002:13.16.58.2 SR8 lists. At --std 2002 the
      *> message cites both 2002 rules.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5922MP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 Q USAGE POINTER.
       PROCEDURE DIVISION.
           MOVE P TO Q.
           STOP RUN.
       END PROGRAM PB5922MP.
