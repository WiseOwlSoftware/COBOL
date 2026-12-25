      *>--- conformance-case
      *> id: evaluate_not_objects_and_optional_words
      *> rules: [2002-FMT-14.8.12.1, 2014-FMT-14.9.12.1, FMT-14.9.13.2,
      *>    2002-GR-14.8.12.3-4, 2002-SR-14.8.12.2-9, 2014-SR-14.9.12.2-10,
      *>    GR-14.9.13.4-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.13.2 (§2014:14.9.12.1, §2002:14.8.12.1): a selection
      *> object is an identifier, a literal or an arithmetic expression,
      *> each with NOT or without it, or a range, whose word THROUGH is
      *> also written THRU and whose alphabet-name may stand without the
      *> optional word IN. END-EVALUATE may be left out.
      *> X is 3 and B is 4. In 1 to 3 the first object is NOT with the
      *> value of X, which does not match, and the second one is NOT
      *> with another value, which does. In 4 the object is an
      *> arithmetic expression without NOT: B + 1 is not X, B - 1 is.
      *> 5: 3 is not in 4 THROUGH 9, and it is in 1 THROUGH 3.
      *> 6: the alphabet AL runs from Z down to A, so K is between P and
      *> D of AL and not between C and A. The program collating sequence
      *> is STANDARD-1, in which no letter is from P to D.
      *> 7: the separator period ends the statement, so the next
      *> sentence is executed whichever phrase was taken.
      *> Fails if one of the forms is refused, or if NOT, the
      *> expression, the range or the alphabet-name is not applied.
       PROGRAM-ID. K6EVFM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS UPWARD.
       SPECIAL-NAMES.
           ALPHABET UPWARD IS STANDARD-1
           ALPHABET AL IS "Z" THRU "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 3.
       01 A PIC 9 VALUE 3.
       01 B PIC 9 VALUE 4.
       01 C PIC X VALUE "K".
       01 LA PIC X VALUE "A".
       01 LC PIC X VALUE "C".
       01 LD PIC X VALUE "D".
       01 LP PIC X VALUE "P".
       PROCEDURE DIVISION.
       MAIN-P.
           EVALUATE X
             WHEN NOT 3 DISPLAY "1 WRONG"
             WHEN NOT 4 DISPLAY "1 NOT LITERAL"
             WHEN OTHER DISPLAY "1 OTHER"
           END-EVALUATE
           EVALUATE X
             WHEN NOT A DISPLAY "2 WRONG"
             WHEN NOT B DISPLAY "2 NOT IDENTIFIER"
             WHEN OTHER DISPLAY "2 OTHER"
           END-EVALUATE
           EVALUATE X
             WHEN NOT B - 1 DISPLAY "3 WRONG"
             WHEN NOT B + 1 DISPLAY "3 NOT EXPRESSION"
             WHEN OTHER DISPLAY "3 OTHER"
           END-EVALUATE
           EVALUATE X
             WHEN B + 1 DISPLAY "4 WRONG"
             WHEN B - 1 DISPLAY "4 EXPRESSION"
             WHEN OTHER DISPLAY "4 OTHER"
           END-EVALUATE
           EVALUATE X
             WHEN 4 THROUGH 9 DISPLAY "5 WRONG"
             WHEN 1 THROUGH 3 DISPLAY "5 THROUGH"
             WHEN OTHER DISPLAY "5 OTHER"
           END-EVALUATE
           EVALUATE C
             WHEN LC THRU LA AL DISPLAY "6 WRONG"
             WHEN LP THRU LD AL DISPLAY "6 ALPHABET"
             WHEN OTHER DISPLAY "6 OTHER"
           END-EVALUATE.
           EVALUATE X
             WHEN 3 DISPLAY "7 LITERAL"
             WHEN OTHER DISPLAY "7 OTHER".
           DISPLAY "7 NEXT SENTENCE".
           STOP RUN.
