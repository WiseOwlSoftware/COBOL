      *>--- conformance-case
      *> id: pb1398_length_of_function_result
      *> rules: [GR-8.5.2.3-4, GR-8.5.2.5-4, GR-8.5.2.10-4,
      *>    2014-GR-8.5.2.2-4, 2014-GR-15.2-1, 2014-GR-15.2-2,
      *>    2014-GR-15.2-3, 2014-RV-15.12.3-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB1398 - a function-identifier is the data item its
      *> type (ISO 15.2) describes, so ISO 15.50.3 r1 and 15.14.3 r1
      *> ("a data item of any class or category", through 8.4.3.2.1 "A
      *> function-identifier references the unique data item that
      *> results from the evaluation of a function") admit EVERY
      *> function result as the argument of FUNCTION LENGTH and
      *> FUNCTION BYTE-LENGTH, one leg per type:
      *>   alphanumeric (15.2 item 1) - 1 byte per position (3, 3);
      *>   national (item 3) - 3 positions, 2 bytes each (3, 6);
      *>   boolean (item 2, implicit usage bit) - positions, and 8 to
      *>     the byte rounded up by 15.14.4 r4: 16 -> 2, 9 -> 2, 8 -> 1;
      *>   integer (item 5) and numeric (item 4) - the 15.4 temporary
      *>     the implementor describes in 15.4.1: the item DISPLAY shows
      *>     (kb/Work PB3951, DOC-A.1-92), here the 4-byte item an
      *>     integer date and a value under 2**31 are (4, 4); a nested
      *>     LENGTH / BYTE-LENGTH result is the folded literal's field,
      *>     one digit position (1, 1). pb3951_length_of_numeric_
      *>     function_result carries the sizes of every function shape.
      *> The index function has its own golden (2023). Before the fix
      *> every line but the first two drew COBOL1627 "argument-1 is
      *> a numeric literal".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1398A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-X        PIC X(3) VALUE "abc".
       01  FN-LENGTH-E1 PIC ZZZZZZZZ9.
       01  FN-BYTE-LENGTH-E1 PIC ZZZZZZZZ9.
       01  FN-LENGTH-E2 PIC ZZZZZZZZ9.
       01  FN-BYTE-LENGTH-E2 PIC ZZZZZZZZ9.
       01  FN-LENGTH-E3 PIC ZZZZZZZZ9.
       01  FN-BYTE-LENGTH-E3 PIC ZZZZZZZZ9.
       01  FN-BYTE-LENGTH-E4 PIC ZZZZZZZZ9.
       01  FN-BYTE-LENGTH-E5 PIC ZZZZZZZZ9.
       01  FN-LENGTH-E4 PIC ZZZZZZZZ9.
       01  FN-BYTE-LENGTH-E6 PIC ZZZZZZZZ9.
       01  FN-LENGTH-E5 PIC ZZZZZZZZ9.
       01  FN-BYTE-LENGTH-E7 PIC ZZZZZZZZ9.
       01  FN-LENGTH-E6 PIC ZZZZZZZZ9.
       01  FN-BYTE-LENGTH-E8 PIC ZZZZZZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH (FUNCTION UPPER-CASE(W-X)) TO
               FN-LENGTH-E1
           DISPLAY "AN-L "
               FN-LENGTH-E1.
           MOVE FUNCTION BYTE-LENGTH (FUNCTION UPPER-CASE(W-X)) TO
               FN-BYTE-LENGTH-E1
           DISPLAY "AN-B "
               FN-BYTE-LENGTH-E1.
           MOVE FUNCTION LENGTH (FUNCTION NATIONAL-OF(W-X)) TO
               FN-LENGTH-E2
           DISPLAY "NA-L "
               FN-LENGTH-E2.
           MOVE FUNCTION BYTE-LENGTH (FUNCTION NATIONAL-OF(W-X)) TO
               FN-BYTE-LENGTH-E2
           DISPLAY "NA-B "
               FN-BYTE-LENGTH-E2.
           MOVE FUNCTION LENGTH (FUNCTION BOOLEAN-OF-INTEGER(5, 16)) TO
               FN-LENGTH-E3
           DISPLAY "BO-L "
               FN-LENGTH-E3.
           MOVE FUNCTION BYTE-LENGTH (FUNCTION BOOLEAN-OF-INTEGER(5,
               16)) TO FN-BYTE-LENGTH-E3
           DISPLAY "BO-B "
               FN-BYTE-LENGTH-E3.
           MOVE FUNCTION BYTE-LENGTH (FUNCTION BOOLEAN-OF-INTEGER(5, 9))
               TO FN-BYTE-LENGTH-E4
           DISPLAY "BO9-B "
               FN-BYTE-LENGTH-E4.
           MOVE FUNCTION BYTE-LENGTH (FUNCTION BOOLEAN-OF-INTEGER(5, 8))
               TO FN-BYTE-LENGTH-E5
           DISPLAY "BO8-B "
               FN-BYTE-LENGTH-E5.
           MOVE FUNCTION LENGTH (FUNCTION INTEGER-OF-DATE(20240101)) TO
               FN-LENGTH-E4
           DISPLAY "IN-L "
               FN-LENGTH-E4.
           MOVE FUNCTION BYTE-LENGTH (FUNCTION
               INTEGER-OF-DATE(20240101)) TO FN-BYTE-LENGTH-E6
           DISPLAY "IN-B "
               FN-BYTE-LENGTH-E6.
           MOVE FUNCTION LENGTH (FUNCTION NUMVAL("12.5")) TO
               FN-LENGTH-E5
           DISPLAY "NU-L "
               FN-LENGTH-E5.
           MOVE FUNCTION BYTE-LENGTH (FUNCTION NUMVAL("12.5")) TO
               FN-BYTE-LENGTH-E7
           DISPLAY "NU-B "
               FN-BYTE-LENGTH-E7.
           MOVE FUNCTION LENGTH (FUNCTION LENGTH(W-X)) TO FN-LENGTH-E6
           DISPLAY "NE-L " FN-LENGTH-E6.
           MOVE FUNCTION BYTE-LENGTH (FUNCTION BYTE-LENGTH(W-X)) TO
               FN-BYTE-LENGTH-E8
           DISPLAY "NE-B "
               FN-BYTE-LENGTH-E8.
           STOP RUN.
