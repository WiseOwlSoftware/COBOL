*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: l1_trim_leading_trailing_multi_arg2
*> rules: [RV-15.96.4-1, RV-15.96.4-2]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:15.96.4 RV1 (LEADING) and r2 (TRAILING) READ THROUGH r5's NESTING — the two returned-value
      *> rules this row is about, each measured with ONE argument-2 and then with SEVERAL.
      *>   r1 "If LEADING is specified, the returned value is a character string that consists of the
      *>      characters in argument-1 beginning from the leftmost character position that does not contain
      *>      any argument-2."
      *>   r2 "If TRAILING is specified, the returned value is a character string that consists of the
      *>      characters in argument-1 beginning from the leftmost character position through the rightmost
      *>      character position after which all characters contain argument-2."
      *>   r5 "If multiple argument-2s are specified, each argument-2 is processed completely in the order
      *>      that they are specified prior to processing the next argument-2."
      *> (cite.py --check 15.96.4 on each of the three sentences -> OK at rules 1, 2 and 5.)
      *> In the 2023 corpus because TRIM arrives at COBOL-2014 and its argument-2 form at COBOL-2023
      *> (E.3.3 item 31).
      *>
      *> ⛔ r1 AND r2 EACH SAY "any argument-2" / "argument-2" IN THE SINGULAR, AND r5 IS WHAT FIXES THE
      *> READING. Taken alone, r1's "does not contain ANY argument-2" reads as a SET UNION over the
      *> argument-2s, and that is exactly what this compiler used to compute — one char[] union and one
      *> TrimStart(set). r5 and its NOTE ("The processing of TRIM (arg-1 arg-2-1 arg-2-2) is the same as
      *> TRIM (TRIM (arg-1 arg-2-1) arg-2-2)") make r1 and r2 rules about ONE argument-2 applied at each
      *> level of a nesting, which is a different function whenever the argument-2 characters INTERLEAVE at
      *> an edge. The NOTE's own example, TRIM("aabbcc" "c" "b") = "aa", agrees under both readings and so
      *> cannot separate them; conformance:cases/15.96.4-Returned-value-rules/pb117_trim_sequential pins the unkeyworded (BOTH) shape and
      *> one LEADING case. This fixture measures r1 and r2 in their own right, each against its union twin.
      *>
      *> Hand-derived, one line at a time, from r1/r2 + r5 — the union answer is written beside every
      *> multi-argument case and differs from the derived one on all four:
      *>   L1  TRIM("bbxbb" LEADING "b")      one argument-2, r1's base case: the leftmost position not
      *>                                      containing 'b' is 3, so the result is "xbb".
      *>   T1  TRIM("bbxbb" TRAILING "b")     r2's base case: the rightmost position after which all
      *>                                      characters are 'b' is 3, so the result is "bbx".
      *>   L2  TRIM("bcba" LEADING "b" "c")   inner leading-'b' -> "cba"; outer leading-'c' -> "ba".
      *>                                      Union {b,c} strips b,c,b and gives "a".
      *>   T2  TRIM("abcb" TRAILING "b" "c")  inner trailing-'b' -> "abc"; outer trailing-'c' -> "ab".
      *>                                      Union {b,c} strips b,c,b and gives "a".
      *>   L3  TRIM("bcba" LEADING "c" "b")   the SAME two characters in the other order: inner leading-'c'
      *>                                      strips nothing ('b' guards the edge) -> "bcba"; outer
      *>                                      leading-'b' -> "cba". Union is order-blind and still gives "a".
      *>   T3  TRIM("abcb" TRAILING "c" "b")  inner trailing-'c' strips nothing -> "abcb"; outer
      *>                                      trailing-'b' -> "abc". Union still gives "a".
      *>   L4  TRIM("abcb" LEADING "a" "b" "c")  THREE argument-2s, to show the fold is a fold and not a
      *>                                      special case for two: 'a' -> "bcb", 'b' -> "cb", 'c' -> "b".
      *>                                      Union {a,b,c} consumes the whole argument and gives a
      *>                                      zero-length result.
      *> L2/L3 and T2/T3 are ORDER-CARRYING PAIRS: they hold argument-1 and the argument-2 SET fixed and
      *> vary only the order, so a reading that ignores order — every set reading does — gives one answer
      *> where the rules give two.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1TRIMLT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION TRIM("bbxbb" LEADING "b") TO R
           IF R = "xbb" DISPLAY "L1 OK" ELSE DISPLAY "L1 BAD [" R "]" END-IF
           MOVE FUNCTION TRIM("bbxbb" TRAILING "b") TO R
           IF R = "bbx" DISPLAY "T1 OK" ELSE DISPLAY "T1 BAD [" R "]" END-IF
           MOVE FUNCTION TRIM("bcba" LEADING "b" "c") TO R
           IF R = "ba" DISPLAY "L2 OK" ELSE DISPLAY "L2 BAD [" R "]" END-IF
           MOVE FUNCTION TRIM("abcb" TRAILING "b" "c") TO R
           IF R = "ab" DISPLAY "T2 OK" ELSE DISPLAY "T2 BAD [" R "]" END-IF
           MOVE FUNCTION TRIM("bcba" LEADING "c" "b") TO R
           IF R = "cba" DISPLAY "L3 OK" ELSE DISPLAY "L3 BAD [" R "]" END-IF
           MOVE FUNCTION TRIM("abcb" TRAILING "c" "b") TO R
           IF R = "abc" DISPLAY "T3 OK" ELSE DISPLAY "T3 BAD [" R "]" END-IF
           MOVE FUNCTION TRIM("abcb" LEADING "a" "b" "c") TO R
           IF R = "b" DISPLAY "L4 OK" ELSE DISPLAY "L4 BAD [" R "]" END-IF
           GOBACK.
       END PROGRAM L1TRIMLT.
*>--- test
*> id: pb117_trim_sequential
*> rules: [RV-15.96.4-1, RV-15.96.4-2, RV-15.96.4-3, RV-15.96.4-5]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB117 — IN THE 2023 CORPUS: TRIM is 2014 and its argument-2 form 2023 (E.3.3 item 31).
      *> FUNCTION TRIM with several argument-2 characters folds SEQUENTIALLY (ISO 15.96.4 r5:
      *> "each argument-2 is processed completely in the order that they are specified"; the NOTE fixes
      *> TRIM(a b c) = TRIM(TRIM(a b) c)). Hand-derived from the rule:
      *>   TRIM("bcab" "c" "b"): inner TRIM("bcab" "c") = "bcab" ('c' guards neither edge), then TRIM(.. "b")
      *>     = "ca". The former set-union gave "a" — the silent wrong answer this pins.
      *>   TRIM("bcab" LEADING "c" "b") same shape (keyword AFTER argument-1, 15.96.2): inner = "bcab", outer leading-'b' = "cab".
      *>   The NOTE's own example TRIM("aabbcc" "c" "b") = "aa" (both readings agree — kept as the r5 text pin).
      *>   Order sensitivity: TRIM("bcab" "b" "c") — inner 'b': "ca"... derive: TRIM("bcab" "b") = "ca"
      *>     (both edges 'b'), then TRIM("ca" "c") = "a". Reversed order gives a DIFFERENT answer than
      *>     "c","b" ("ca") — the order-carrying proof.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB117TR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION TRIM("bcab" "c" "b") TO R
           IF R = "ca" DISPLAY "SEQ OK" ELSE DISPLAY "SEQ BAD [" R "]" END-IF
           MOVE FUNCTION TRIM("bcab" LEADING "c" "b") TO R
           IF R = "cab" DISPLAY "LEAD OK" ELSE DISPLAY "LEAD BAD [" R "]" END-IF
           MOVE FUNCTION TRIM("aabbcc" "c" "b") TO R
           IF R = "aa" DISPLAY "NOTE OK" ELSE DISPLAY "NOTE BAD [" R "]" END-IF
           MOVE FUNCTION TRIM("bcab" "b" "c") TO R
           IF R = "a" DISPLAY "ORDER OK" ELSE DISPLAY "ORDER BAD [" R "]" END-IF
           MOVE FUNCTION TRIM("  x  ") TO R
           IF R = "x" DISPLAY "SPACE OK" ELSE DISPLAY "SPACE BAD [" R "]" END-IF
           GOBACK.
END PROGRAM PB117TR.
*>--- test
*> id: l1_trim_zero_length_result
*> rules: [RV-15.96.4-4]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:15.96.4 RV4 — FUNCTION TRIM RETURNS A ZERO-LENGTH VALUE ON EACH OF THE RULE'S THREE ANTECEDENTS.
      *> r4 word for word: "If argument-1 contains only characters that are argument-2, spaces if argument-2 is
      *> not specified, or argument-1 is of length zero, the returned value is of length zero."
      *>   python scripts/spec/cite.py --check 15.96.4 "If argument-1 contains only characters that are
      *>   argument-2, spaces if argument-2 is not specified, or argument-1 is of length zero, the returned value
      *>   is of length zero."  ->  OK  §2023:15.96.4 RV4  (Returned value rules)
      *>
      *> ⛔ THE INSTRUMENT IS FUNCTION LENGTH OF THE RESULT, NOT A MOVE. r4 is a statement about the LENGTH of
      *> the returned value, and a MOVE into a fixed receiver renders an EMPTY result and a correct one
      *> identically — §2023:14.9.25.4 GR6a: "When an alphanumeric, alphanumeric-edited, national, or national-edited
      *> data item is a receiving operand, alignment and any necessary space filling shall take place as defined
      *> in 14.6.8" — so the fill is the RECEIVER's, not the function value's, and every one of the TRIM call
      *> sites already in the corpus would read the same whether r4 held or not.
      *> §2023:8.4.3.1.2's Format 1 is "function-identifier-1", so a function reference IS an identifier, and
      *> §2023:8.4.3.2.1 says "A function-identifier references the unique data item that results from the evaluation
      *> of a function" — exactly what §2023:15.50.3 AR1 admits ("a data item of any class or category").
      *>
      *>   ALLSP  argument-1 is five spaces and NO argument-2 is written, so §2023:15.96.3 AR3a supplies argument-2
      *>          "as though an alphanumeric space had been specified" — argument-1 then "contains only
      *>          characters that are argument-2" -> length 0.
      *>   LEAD   r4 carries NO LEADING/TRAILING qualifier, so it governs those forms too: r1's "leftmost
      *>   TRAIL  character position that does not contain any argument-2" does not exist for an all-space
      *>          argument-1, and r2's "rightmost character position after which all characters contain
      *>          argument-2" likewise leaves nothing -> 0 and 0.
      *>   ALLA2  argument-1 is "0000" and argument-2 is the single character "0" — the explicit argument-2 form,
      *>          COBOL-2023 (Annex E.3.3 item 31: "FUNCTION TRIM. The TRIM function has been enhanced to
      *>          truncate removing characters other than space."). r4's FIRST antecedent, read literally -> 0.
      *>   ZEROL  argument-1 is a DYNAMIC LENGTH item (§2023:8.5.1.10) whose CURRENT length is zero after MOVE "" —
      *>          r4's third antecedent, "argument-1 is of length zero". §2023:15.96.3 AR1 requires argument-1 to be
      *>          "a DATA ITEM of class alphabetic, alphanumeric, or national", and a dynamic-length elementary
      *>          item at current length zero is the only zero-length data item the language provides; a
      *>          zero-length LITERAL would not satisfy r1, which is why this leg is not written
      *>          FUNCTION TRIM("").
      *>   CTRL   the control that makes the five zeros a MEASUREMENT rather than a broken channel: "  AB  "
      *>          under r3 keeps "AB" -> 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1TRIMR4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-SP PIC X(5) VALUE SPACES.
       01 T-Z  PIC X(4) VALUE "0000".
       01 T-D  PIC X DYNAMIC LENGTH LIMIT IS 10.
       01 T-M  PIC X(6) VALUE "  AB  ".
       01 T-N  PIC 9(2).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION LENGTH(FUNCTION TRIM(T-SP)) TO T-N.
           DISPLAY "ALLSP=" T-N.
           MOVE FUNCTION LENGTH(FUNCTION TRIM(T-SP LEADING)) TO T-N.
           DISPLAY "LEAD=" T-N.
           MOVE FUNCTION LENGTH(FUNCTION TRIM(T-SP TRAILING)) TO T-N.
           DISPLAY "TRAIL=" T-N.
           MOVE FUNCTION LENGTH(FUNCTION TRIM(T-Z "0")) TO T-N.
           DISPLAY "ALLA2=" T-N.
           MOVE "" TO T-D.
           MOVE FUNCTION LENGTH(FUNCTION TRIM(T-D)) TO T-N.
           DISPLAY "ZEROL=" T-N.
           MOVE FUNCTION LENGTH(FUNCTION TRIM(T-M)) TO T-N.
           DISPLAY "CTRL=" T-N.
           GOBACK.
       END PROGRAM L1TRIMR4.
*>--- test
*> id: l1_trim_zero_length_result_2014
*> rules: [RV-15.96.4-4]
*> accept: [2014]
*> portable: unverified
*>---
      *> ISO §2023:15.96.4 RV4 — TRIM's ZERO-LENGTH RETURN AT THE 2014 EDITION, where TRIM takes argument-1 and the
      *> LEADING/TRAILING phrase only. r4 word for word: "If argument-1 contains only characters that are
      *> argument-2, spaces if argument-2 is not specified, or argument-1 is of length zero, the returned value
      *> is of length zero."
      *>   python scripts/spec/cite.py --check 15.96.4 "the returned value is of length zero"
      *>   ->  OK  §2023:15.96.4 RV4  (Returned value rules)
      *>
      *> The row's editions are 2014,2023: TRIM is COBOL-2014, and the EXPLICIT argument-2 form is the COBOL-2023
      *> enhancement (Annex E.3.3 item 31 — "FUNCTION TRIM. The TRIM function has been enhanced to truncate
      *> removing characters other than space."; the edition gate is pinned by
      *> negative/pb124-trim-all-below-2023). So r4's FIRST antecedent is reached HERE through §2023:15.96.3 AR3a's
      *> implied argument-2 ("as though an alphanumeric space had been specified") and at 2023 through a written
      *> argument-2 as well (2023/l1_trim_zero_length_result). The BEHAVIOUR is identical across both editions;
      *> only the syntax available to reach the antecedent differs, which is why there are two files.
      *>
      *>   ALLSP  five spaces, no argument-2 -> r3a supplies the space -> "contains only characters that are
      *>          argument-2" -> length 0.
      *>   LEAD   r4 carries no LEADING/TRAILING qualifier and governs those forms too: r1's "leftmost character
      *>   TRAIL  position that does not contain any argument-2" does not exist here, and r2's "rightmost
      *>          character position after which all characters contain argument-2" leaves nothing -> 0 and 0.
      *>   ZEROL  a DYNAMIC LENGTH item (§2023:8.5.1.10) at current length zero after MOVE "" — r4's third antecedent,
      *>          "argument-1 is of length zero", and the only zero-length DATA ITEM §2023:15.96.3 AR1 admits ("a data
      *>          item of class alphabetic, alphanumeric, or national").
      *>   CTRL   the non-empty control: "  AB  " under r3 keeps "AB" -> 2.
      *> Measured with FUNCTION LENGTH of the RESULT, because a MOVE into a fixed receiver renders an empty
      *> result and a correct one identically — §2023:14.9.25.4 GR6a puts the "necessary space filling" on the
      *> RECEIVING operand (§2023:14.6.8), never on the function value. §2023:8.4.3.2.1: "A function-identifier references
      *> the unique data item that results from the evaluation of a function", which §2023:15.50.3 AR1 admits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1TRIMR414.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Q-SP PIC X(5) VALUE SPACES.
       01 Q-D  PIC X DYNAMIC LENGTH LIMIT IS 10.
       01 Q-M  PIC X(6) VALUE "  AB  ".
       01 Q-N  PIC 9(2).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION LENGTH(FUNCTION TRIM(Q-SP)) TO Q-N.
           DISPLAY "ALLSP=" Q-N.
           MOVE FUNCTION LENGTH(FUNCTION TRIM(Q-SP LEADING)) TO Q-N.
           DISPLAY "LEAD=" Q-N.
           MOVE FUNCTION LENGTH(FUNCTION TRIM(Q-SP TRAILING)) TO Q-N.
           DISPLAY "TRAIL=" Q-N.
           MOVE "" TO Q-D.
           MOVE FUNCTION LENGTH(FUNCTION TRIM(Q-D)) TO Q-N.
           DISPLAY "ZEROL=" Q-N.
           MOVE FUNCTION LENGTH(FUNCTION TRIM(Q-M)) TO Q-N.
           DISPLAY "CTRL=" Q-N.
           GOBACK.
       END PROGRAM L1TRIMR414.
