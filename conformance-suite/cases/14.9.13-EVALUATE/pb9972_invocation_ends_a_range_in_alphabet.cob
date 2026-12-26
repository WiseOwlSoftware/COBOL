      *>--- conformance-case
      *> id: pb9972_invocation_ends_a_range_in_alphabet
      *> rules: [SR-14.9.13.3-3, 2014-SR-14.9.12.2-3,
      *>    2002-SR-14.8.12.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.13.2 writes a range as "identifier-3 THROUGH
      *> identifier-4" and the phrase IN alphabet-name-1, and an
      *> object property and an inline method invocation are
      *> identifiers (§2023:8.4.3.1.2).
      *> The alphabet has the order z y x c b a, so y, x, c and b are
      *> in the range that begins with y and ends with b, and z and a
      *> are not. The native order would have none of them in it.
      *> The method shows when it is invoked: the test of z ends with
      *> the first end of the range (§2023:8.8.4.13 GR1), so only the
      *> test of c invokes it, once.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB9972K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O-PROP PIC X VALUE "b" PROPERTY.
       PROCEDURE DIVISION.
       METHOD-ID. F.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X.
       01 R PIC X.
       PROCEDURE DIVISION USING A RETURNING R.
           DISPLAY "INVOKED"
           MOVE A TO R.
       END METHOD F.
       END OBJECT.
       END CLASS PB9972K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9972P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS "z" "y" "x" "c" "b" "a".
       REPOSITORY.
           CLASS PB9972K
           PROPERTY O-PROP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB9972K.
       01 X PIC X.
       01 B PIC X VALUE "b".
       01 T.
          05 TE PIC X OCCURS 6 INDEXED BY IX.
       PROCEDURE DIVISION.
       P1.
           INVOKE PB9972K "NEW" RETURNING O
           MOVE "zyxcba" TO T
           PERFORM VARYING IX FROM 1 BY 1 UNTIL IX > 6
             MOVE TE (IX) TO X
             EVALUATE X
               WHEN "y" THRU O-PROP OF O IN AL DISPLAY X " IN"
               WHEN OTHER DISPLAY X " OUT"
             END-EVALUATE
           END-PERFORM
           EVALUATE "z"
             WHEN "y" THRU O :: "F" (B) IN AL DISPLAY "z IN"
             WHEN OTHER DISPLAY "z OUT"
           END-EVALUATE
           EVALUATE "c"
             WHEN "y" THRU O :: "F" (B) IN AL DISPLAY "c IN"
             WHEN OTHER DISPLAY "c OUT"
           END-EVALUATE
           STOP RUN.
       END PROGRAM PB9972P.
