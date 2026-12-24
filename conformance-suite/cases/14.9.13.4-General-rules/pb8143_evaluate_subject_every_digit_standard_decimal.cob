      *>--- conformance-case
      *> id: pb8143_evaluate_subject_every_digit_standard_decimal
      *> rules: [GR-14.9.13.4-3, GR-14.9.13.4-4]
      *> accept: {from: 2014}
      *> requires: [A.3-3]
      *> source-format: fixed
      *>---
      *> kb/Work PB8143 - EVALUATE assigns the subject its value at the
      *> beginning of the statement, "a numeric value according to the
      *> rules for evaluating an arithmetic expression" (§2023:14.9.13.4
      *> GR3c), and compares that value with each object (GR4). Under
      *> ARITHMETIC IS STANDARD-DECIMAL the value has 34 digits
      *> (§2023:8.8.1.5.2 GR1); each subject is read by more than one
      *> WHEN phrase.
      *>   A  a product of three 18-digit items, 54 digits
      *>   B  10 ** 30, 31 digits
      *>   C  ABS of an item of 25 integer digits and 2 decimals
      *>   D  2 ** 128 - 1, which 34 digits do not tell from 2 ** 128 -
      *>      2
      *>   E  34!, 39 digits, in a range
      *>   F  a quotient that does not terminate, in a range
      *> A subject held in a 38-digit item is cut and takes WHEN OTHER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8143D.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D128 PIC 1(128).
       01 T PIC 9(18) VALUE 999999999999999999.
       01 N PIC S9(25)V99.
       PROCEDURE DIVISION.
       MAIN.
           MOVE ALL B"1" TO D128.
           MOVE -1234567890123456789012345.67 TO N.
           EVALUATE T * T * T
               WHEN 1
                   DISPLAY "A ONE"
               WHEN T * T * T
                   DISPLAY "A MATCH"
               WHEN OTHER
                   DISPLAY "A NO MATCH"
           END-EVALUATE.
           EVALUATE 10 ** 30
               WHEN 1
                   DISPLAY "B ONE"
               WHEN 1000000000000000000000000000000
                   DISPLAY "B MATCH"
               WHEN OTHER
                   DISPLAY "B NO MATCH"
           END-EVALUATE.
           EVALUATE FUNCTION ABS (N)
               WHEN 1
                   DISPLAY "C ONE"
               WHEN 1234567890123456789012345.67
                   DISPLAY "C MATCH"
               WHEN OTHER
                   DISPLAY "C NO MATCH"
           END-EVALUATE.
           EVALUATE FUNCTION INTEGER-OF-BOOLEAN (D128)
               WHEN 1
                   DISPLAY "D ONE"
               WHEN 2 ** 128 - 2
                   DISPLAY "D MATCHES ONE LESS"
               WHEN 2 ** 128 - 1
                   DISPLAY "D MATCH"
               WHEN OTHER
                   DISPLAY "D NO MATCH"
           END-EVALUATE.
           EVALUATE FUNCTION FACTORIAL (34)
               WHEN 1 THRU 10 ** 38
                   DISPLAY "E BELOW"
               WHEN 10 ** 38 THRU 10 ** 39
                   DISPLAY "E IN RANGE"
               WHEN OTHER
                   DISPLAY "E OUT OF RANGE"
           END-EVALUATE.
           EVALUATE 1 / 3
               WHEN 1
                   DISPLAY "F ONE"
               WHEN 0.3333333333 THRU 0.3333333334
                   DISPLAY "F IN RANGE"
               WHEN OTHER
                   DISPLAY "F OUT OF RANGE"
           END-EVALUATE.
           STOP RUN.
