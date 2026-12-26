      *>--- conformance-case
      *> id: pb9973_subscript_before_in_alphabet
      *> rules: [SR-14.9.13.3-3, 2014-SR-14.9.12.2-3,
      *>    2002-SR-14.8.12.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.13.2 writes the phrase IN alphabet-name-1 after
      *> identifier-4, which may be subscripted (§2023:8.4.2.3.2) or
      *> reference-modified (§2023:8.4.3.1.2 Format 3). The word after
      *> IN is no qualifier there, since the qualifiers come before the
      *> subscripts.
      *> In the alphabet the order is z c b a: c is in the range from
      *> z to b, and a is not in the range from z to c. The native
      *> order would have neither in a range.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9973P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS "z" "c" "b" "a".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          02 TB PIC X OCCURS 3.
       01 A PIC X(3) VALUE "xbz".
       PROCEDURE DIVISION.
       P1.
           MOVE "abc" TO G
           EVALUATE "c"
             WHEN "z" THRU TB (2) IN AL DISPLAY "SUBSCRIPT IN"
             WHEN OTHER DISPLAY "SUBSCRIPT OUT"
           END-EVALUATE
           EVALUATE "a"
             WHEN "z" THRU TB IN G (3) IN AL DISPLAY "QUALIFIED IN"
             WHEN OTHER DISPLAY "QUALIFIED OUT"
           END-EVALUATE
           EVALUATE "c"
             WHEN "z" THRU A (2:1) IN AL DISPLAY "MODIFIED IN"
             WHEN OTHER DISPLAY "MODIFIED OUT"
           END-EVALUATE
           STOP RUN.
