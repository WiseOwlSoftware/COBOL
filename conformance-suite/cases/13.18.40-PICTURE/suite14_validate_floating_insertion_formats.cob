      *>--- conformance-case
      *> id: suite14_validate_floating_insertion_formats
      *> rules: [GR-13.18.40.4-15, 2014-GR-13.18.40.3-14,
      *>    2002-GR-13.16.38.3-14]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2014:13.18.40.3 GR14: "Each symbol '1' represents a boolean
      *> position that will be checked to contain a boolean character."
      *> The first three contents are what editing stores: an insertion
      *> character within a floating or suppressed string is itself
      *> where a digit stands to its left, and the space, the sign or
      *> the asterisk otherwise. The last two put another character in
      *> such a position, or a character other than 0 and 1 in a boolean
      *> item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1UV7BEJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 F1 PIC ++B++9.
          05 F2 PIC --/--9.
          05 F3 PIC $$,$$9.
          05 F4 PIC **,**9.
          05 F5 PIC ++0++9.
          05 F6 PIC 1(3).
          05 F7 PIC *9.
       01 REC-X REDEFINES REC PIC X(35).
       01 ST.
          05 S-F1 PIC X
             VALIDATE-STATUS "E" WHEN ERROR ON FORMAT
                FOR F1
             VALIDATE-STATUS "." WHEN NO ERROR ON FORMAT
                FOR F1.
          05 S-F2 PIC X
             VALIDATE-STATUS "E" WHEN ERROR ON FORMAT
                FOR F2
             VALIDATE-STATUS "." WHEN NO ERROR ON FORMAT
                FOR F2.
          05 S-F3 PIC X
             VALIDATE-STATUS "E" WHEN ERROR ON FORMAT
                FOR F3
             VALIDATE-STATUS "." WHEN NO ERROR ON FORMAT
                FOR F3.
          05 S-F4 PIC X
             VALIDATE-STATUS "E" WHEN ERROR ON FORMAT
                FOR F4
             VALIDATE-STATUS "." WHEN NO ERROR ON FORMAT
                FOR F4.
          05 S-F5 PIC X
             VALIDATE-STATUS "E" WHEN ERROR ON FORMAT
                FOR F5
             VALIDATE-STATUS "." WHEN NO ERROR ON FORMAT
                FOR F5.
          05 S-F6 PIC X
             VALIDATE-STATUS "E" WHEN ERROR ON FORMAT
                FOR F6
             VALIDATE-STATUS "." WHEN NO ERROR ON FORMAT
                FOR F6.
          05 S-F7 PIC X
             VALIDATE-STATUS "E" WHEN ERROR ON FORMAT
                FOR F7
             VALIDATE-STATUS "." WHEN NO ERROR ON FORMAT
                FOR F7.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE ALL "?" TO ST
           MOVE "   +12    -5   $12*****5   +12101*5"
               TO REC-X(1:35)
           VALIDATE REC
           DISPLAY ST
           MOVE ALL "?" TO ST
           MOVE "+1 234-1/234$1,234*1,234+1023400015"
               TO REC-X(1:35)
           VALIDATE REC
           DISPLAY ST
      *> 123 edited: the floating character stands in the position of
      *> the simple insertion symbol.
           MOVE ALL "?" TO ST
           MOVE "  +123  -123  $123***123  +123010*5"
               TO REC-X(1:35)
           VALIDATE REC
           DISPLAY ST
           MOVE ALL "?" TO ST
           MOVE "+1+234-1 234$ ,234*1*234+1 2341A1 5"
               TO REC-X(1:35)
           VALIDATE REC
           DISPLAY ST
           MOVE ALL "?" TO ST
           MOVE "1 234+-1/ 34$1$234  1234+1+23412 5*"
               TO REC-X(1:35)
           VALIDATE REC
           DISPLAY ST
           STOP RUN.
