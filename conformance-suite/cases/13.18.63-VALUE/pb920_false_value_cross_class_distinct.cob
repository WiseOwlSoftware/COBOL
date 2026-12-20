*>--- conformance-case
*> id: pb920_false_value_cross_class_distinct
*> rules: [SR-13.18.63.3-27]
*> accept: {from: 2002}
*> source-format: free
*>---
      *> kb/Work PB920 - SR27 IS A DISTINCTNESS SCREEN. ISO 13.18.63.3 SR27, first sentence: "The value of
      *> literal-4 shall not be equal to the value of any occurrence of literal-2." The rule forbids an EQUAL
      *> pair, so a pair whose values differ is conforming source and shall compile, on every subject.
      *>
      *> A condition-name over a numeric-edited conditional variable writes the item's edited image (SR7; SR6
      *> admits a numeric literal only in formats 1, 2 and 4, kb/Work PB7278), and 8.8.4.2.1's NOTE makes the
      *> comparison an alphanumeric one: "All comparisons involving numeric-edited data items are alphanumeric
      *> or national comparisons".
      *>
      *> Expected values, COMPUTED FROM THE STANDARD (not measured):
      *>   X (PIC ZZ9.99): 14.9.39.4 GR6 places literal-2 " 10.00" as written -> X = " 10.00", and 8.8.4.5.3
      *>     GR2 makes X-TEN TRUE. GR7 then places literal-4 " 11.00" -> X = " 11.00", and " 11.00" = " 10.00"
      *>     is false, so X-TEN is FALSE.
      *>   Y (PIC ZZ9.99): literal-2 " 10.00", literal-4 "  0.00" (ZZ9.99 over the value zero suppresses both
      *>     Z positions); " 10.00" <> "  0.00".
      *>   N (PIC 9(3)): SR27 a)'s algebraic arm on a NUMERIC subject - 5 and 7 are unequal numbers, so
      *>     the entry stands; GR6 stores 005 and GR7 stores 007 (13.18.63.3 SR2, no truncation).
      *>   A (PIC X(3)): SR27 b)'s character arm under the native runtime collating sequence - "ABC" and
      *>     "ZZZ" are unequal, so the entry stands; 8.8.4.2.7's equal-length comparison decides the IFs.
      *>
      *> The FALSE phrase and SET condition-name TO FALSE are COBOL-2002 introductions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB920XDIST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X               PIC ZZ9.99.
           88  X-TEN       VALUE " 10.00" WHEN SET TO FALSE IS " 11.00".
       01  Y               PIC ZZ9.99.
           88  Y-TEN       VALUE " 10.00" WHEN SET TO FALSE IS "  0.00".
       01  N               PIC 9(3).
           88  N-FIVE      VALUE 5 WHEN SET TO FALSE IS 7.
       01  A               PIC X(3).
           88  A-ABC       VALUE "ABC" WHEN SET TO FALSE IS "ZZZ".
01  N-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           SET X-TEN TO TRUE
           DISPLAY "XT=[" X "]"
           IF X-TEN DISPLAY "XT-ON=yes" ELSE DISPLAY "XT-ON=no" END-IF
           SET X-TEN TO FALSE
           DISPLAY "XF=[" X "]"
           IF X-TEN DISPLAY "XF-ON=yes" ELSE DISPLAY "XF-ON=no" END-IF
           SET Y-TEN TO TRUE
           DISPLAY "YT=[" Y "]"
           SET Y-TEN TO FALSE
           DISPLAY "YF=[" Y "]"
           IF Y-TEN DISPLAY "YF-ON=yes" ELSE DISPLAY "YF-ON=no" END-IF
           SET N-FIVE TO TRUE
           MOVE N TO N-E
           DISPLAY "NT=[" N-E "]"
           SET N-FIVE TO FALSE
           MOVE N TO N-E
           DISPLAY "NF=[" N-E "]"
           IF N-FIVE DISPLAY "NF-ON=yes" ELSE DISPLAY "NF-ON=no" END-IF
           SET A-ABC TO TRUE
           DISPLAY "AT=[" A "]"
           SET A-ABC TO FALSE
           DISPLAY "AF=[" A "]"
           IF A-ABC DISPLAY "AF-ON=yes" ELSE DISPLAY "AF-ON=no" END-IF
           DISPLAY "DONE"
           STOP RUN.
