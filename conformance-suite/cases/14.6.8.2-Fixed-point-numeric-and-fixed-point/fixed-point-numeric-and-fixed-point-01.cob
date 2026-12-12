      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1c01_move_implied_point
      *> rules: [GR-14.6.8.2-3]
      *> accept: [85]
      *>---
      *> ISO §2023:14.6.8.2 GR3 — a receiver with no decimal point
      *> specification has its point after its rightmost digit
      *> THE RULE: "If the data description of the receiving data item
      *> does not include an explicit decimal point specification, the
      *> data item is treated as if it had an assumed decimal point
      *> immediately following its rightmost digit."
      *>   cite.py --check 14.6.8.2 "If the data description of the
      *>     receiving data item does not include an explicit decimal
      *>     point specification, the data item is treated as if it had
      *>     an assumed decimal point immediately following its
      *>     rightmost digit" -> OK §2023:14.6.8.2 GR3
      *>   cite.py --check 14.6.8.2 "If the receiving operand is a
      *>     fixed-point numeric item, the data is aligned by decimal
      *>     point and is transferred to the receiving digits with zero
      *>     fill or truncation on either end as required"
      *>     -> OK §2023:14.6.8.2 GR4
      *> No receiver below has V, '.', or P, so each is an integer
      *> receiver; r4 then aligns on that point: every fraction digit
      *> is truncated, integer digits are right-aligned and zero
      *> filled. A point anywhere else would move the digits (a point
      *> before the first digit would make line A 45600).
      *> DERIVATION of every .out line:
      *>   N5 PIC 9(5) <- 123.456: int 123, fraction cut   -> A [  123]
      *>   N5 PIC 9(5) <- S3 (9(3)V9(3)) = 987.654          -> B [  987]
      *>   N2 PIC 99   <- 0.5: int 0                        -> C [ 0]
      *>   N3 PIC 999  <- 12345.9: high-order 12 truncated  -> D [345]
      *>   E3 PIC ZZ9 (edited, no point) <- 7.9: int 7, Z Z
      *>      suppress the leading zeros                    -> E [  7]
      *>   E4 PIC 9B99 <- 123.99: 123, B inserts a space    -> F [1 23]
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C01M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S3 PIC 9(3)V9(3) VALUE 987.654.
       01 N5 PIC 9(5).
       01 N2 PIC 99.
       01 N3 PIC 999.
       01 E3 PIC ZZ9.
       01 E4 PIC 9B99.
       01  N5-E PIC ZZZZ9.
       01  N2-E PIC Z9.
       01  N3-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 123.456 TO N5
           MOVE N5 TO N5-E
           DISPLAY "A [" N5-E "]"
           MOVE S3 TO N5
           MOVE N5 TO N5-E
           DISPLAY "B [" N5-E "]"
           MOVE 0.5 TO N2
           MOVE N2 TO N2-E
           DISPLAY "C [" N2-E "]"
           MOVE 12345.9 TO N3
           MOVE N3 TO N3-E
           DISPLAY "D [" N3-E "]"
           MOVE 7.9 TO E3
           DISPLAY "E [" E3 "]"
           MOVE 123.99 TO E4
           DISPLAY "F [" E4 "]"
           EXIT PROGRAM.
       END PROGRAM L1C01M.
      *>--- test
      *> id: l1c01_move_edited_truncation
      *> rules: [GR-14.6.8.2-5]
      *> accept: [85]
      *>---
      *> ISO §2023:14.6.8.2 GR5 — numeric-edited receiver: alignment, zero
      *> fill AND truncation at both ends, then editing
      *> THE RULE: "If the receiving operand is a fixed-point
      *> numeric-edited item, further alignment, zero fill or
      *> truncation, and transfer of digits take place as described in
      *> the general rules and editing rules in 13.18.40, PICTURE
      *> clause."
      *>   cite.py --check 14.6.8.2 "If the receiving operand is a
      *>     fixed-point numeric-edited item, further alignment, zero
      *>     fill or truncation, and transfer of digits take place"
      *>     -> OK §2023:14.6.8.2 GR5
      *>   cite.py --check 13.18.40.5 "Simple insertion editing results
      *>     in the insertion character occupying the same character
      *>     position in the edited item as the associated symbol"
      *>     -> OK §2023:13.18.40.5 GR3
      *>   cite.py --check 13.18.40.5 "Special insertion editing results
      *>     in the period character occupying the same character
      *>     position in the edited item as the symbol"
      *>     -> OK §2023:13.18.40.5 GR4
      *>   cite.py --check 13.18.40.5 "The second floating symbol
      *>     represents the leftmost limit of the numeric data that may
      *>     be stored in the item" -> OK §2023:13.18.40.5 GR6
      *>   cite.py --check 13.18.40.5 "If truncation occurs, the value
      *>     of the data that is used for editing is the value after
      *>     truncation as specified in 14.6.8" -> OK §2023:13.18.40.5 GR6
      *>   cite.py --check 13.18.40.5 "a single occurrence of the
      *>     replacement character(s) is (are) placed into the character
      *>     position(s) immediately preceding whichever of the
      *>     following is encountered first" -> OK §2023:13.18.40.5 GR6
      *>   cite.py --check 13.18.40.5 "the corresponding replacement
      *>     character is placed into any character position immediately
      *>     preceding whichever of the following is encountered first"
      *>     -> OK §2023:13.18.40.5 GR7
      *> Alignment is on the mask's '.'; digits beyond the mask's digit
      *> positions are cut at EITHER end, missing ones are zero filled.
      *> DERIVATION of every .out line:
      *>   A 999.99    <- 12345.678: int 345 (12 cut, high end),
      *>               frac 67 (8 cut, low end)          -> A [345.67]
      *>   B ZZ9.9     <- 1.99: frac 9 (low 9 cut); 001, Z Z
      *>               suppress the two zeros            -> B [  1.9]
      *>   C 9999.99   <- 3.5: zero fill at both ends    -> C [0003.50]
      *>   D ZZZ9.99   <- 3.5: 0003.50, Z Z Z suppress   -> D [   3.50]
      *>   E $$$9      <- 12345: digit positions are the 2nd $, 3rd $
      *>               and 9 = 3 digits: 345 (12 cut); first nonzero
      *>               at the 2nd $, so $ in position 1  -> E [$345]
      *>   F Z,ZZ9.99  <- 1234.567: 1234 fills all 4 int positions,
      *>               frac 56 (7 cut); nothing suppressed
      *>                                                 -> F [1,234.56]
      *>   G $$,$$9.99 <- 12.3: digits 0012.30; first nonzero at the
      *>               3rd $ (pos 5), so $ at pos 4; pos 1-3, with the
      *>               embedded ',', are spaces        -> G [   $12.30]
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C01N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EA PIC 999.99.
       01 EB PIC ZZ9.9.
       01 EC PIC 9999.99.
       01 ED PIC ZZZ9.99.
       01 EE PIC $$$9.
       01 EF PIC Z,ZZ9.99.
       01 EG PIC $$,$$9.99.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 12345.678 TO EA
           DISPLAY "A [" EA "]"
           MOVE 1.99 TO EB
           DISPLAY "B [" EB "]"
           MOVE 3.5 TO EC
           DISPLAY "C [" EC "]"
           MOVE 3.5 TO ED
           DISPLAY "D [" ED "]"
           MOVE 12345 TO EE
           DISPLAY "E [" EE "]"
           MOVE 1234.567 TO EF
           DISPLAY "F [" EF "]"
           MOVE 12.3 TO EG
           DISPLAY "G [" EG "]"
           EXIT PROGRAM.
       END PROGRAM L1C01N.
