      *>--- conformance-case
      *> id: pb8184_inspect_signed_national_characters
      *> rules: [GR-14.9.22.4-4, GR-14.9.22.4-17, 2014-GR-14.9.21.3-4,
      *>    2014-GR-14.9.21.3-17, 2002-GR-14.8.21.3-3,
      *>    2002-GR-14.8.21.3-16]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> A signed numeric item of usage national is inspected as an
      *> unsigned one "excluding any separate sign position", and that one
      *> "as though it had been redefined as category national"
      *> (2002:14.8.21.3 GR3 c and d, 2014:14.9.21.3 GR4 c and d,
      *> 2023:14.9.22.4 GR4 c and d); the sign is retained, and what a
      *> phrase puts in need not be a digit.
      *> The item is of class numeric, so its literals are not of class
      *> national (2023:14.9.22.3 SR4, 2002 and 2014: the same SR4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8184N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC S9(3) USAGE NATIONAL SIGN TRAILING SEPARATE.
       01 TN REDEFINES T PIC N(4).
       01 L PIC S9(3) USAGE NATIONAL SIGN LEADING SEPARATE.
       01 LN REDEFINES L PIC N(4).
       01 U PIC 9(3) USAGE NATIONAL.
       01 UN REDEFINES U PIC N(3).
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           PERFORM SET-UP.
           INSPECT T REPLACING ALL "2" BY "Z".
           INSPECT L REPLACING ALL "2" BY "Z".
           INSPECT U REPLACING ALL "2" BY "Z".
           IF TN = N"1Z3-" AND LN = N"-1Z3" AND UN = N"1Z3"
               DISPLAY "REPLACING PASS"
           ELSE
               DISPLAY "REPLACING FAIL"
           END-IF.
           PERFORM SET-UP.
           INSPECT T CONVERTING "13" TO "A*".
           INSPECT L CONVERTING "13" TO "A*".
           INSPECT U CONVERTING "13" TO "A*".
           IF TN = N"A2*-" AND LN = N"-A2*" AND UN = N"A2*"
               DISPLAY "CONVERTING PASS"
           ELSE
               DISPLAY "CONVERTING FAIL"
           END-IF.
           STOP RUN.
       SET-UP.
           MOVE -123 TO T.
           MOVE -123 TO L.
           MOVE 123 TO U.
