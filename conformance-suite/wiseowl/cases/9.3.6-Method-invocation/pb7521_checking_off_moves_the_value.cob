*>--- conformance-case
*> id: pb7521_checking_off_moves_the_value
*> rules: [GR-9.3.6-L3.4, GR-9.3.6-L3.7, GR-14.2.3-9]
*> accept: {from: 2014}
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB7521 - under --conformance-checking off a typed INVOKE whose argument or returning item does not
      *> conform but does match is bound, and the value crosses by the MOVE the match proved valid
      *> (docs/conformance D-NONCONFORMING-ACTIVATION). It crashed the compiler (UnbuiltPlaceException) for every
      *> pair whose formal is numeric and whose argument is not, and for every returning item of another description.
      *> THE MATCH. 9.3.6 rule 4 d): a BY CONTENT formal that "may be a receiving data item in a MOVE statement with the
      *> parameter of the invocation as a sending data item" (cite.py --check "§2023:9.3.6 GRL3.4d" -> OK); rule 7: a
      *> returning item that "may be a sending item in a MOVE statement" with the invocation's as the receiver
      *> (OK §2023:9.3.6 GRL3.7). Every pair below is a valid MOVE (Table 16), so each method is located and runs.
      *> THE CONFORMANCE, WHICH THE CHECKING WOULD REFUSE. 14.2.3 GR9 fills a numeric formal's record by "a COMPUTE
      *> statement without the ROUNDED phrase" (OK §2023:14.2.3 GR9), which no alphanumeric, numeric-edited or
      *> national argument is an operand of; 14.8.3.3 delivers only between items of one description. The standard
      *> states no result for those crossings; WiseOwl's determination is the MOVE.
      *> THE MOVE. An alphanumeric or national sender "is treated as if it were an unsigned integer of category numeric"
      *> whose digits are its character positions (OK §2023:14.9.25.4 GR6d.3); a numeric-edited one is de-edited, "de-editing
      *> establishes the operand's numeric value" (OK §2023:14.9.25.4 GR6d.1); the value "is aligned by decimal point and is
      *> transferred to the receiving digits with zero fill or truncation on either end as required" (OK §2023:14.6.8.2).
      *> DERIVATION:
      *>   NUM  PIC X(4) "0042" BY CONTENT into PIC 9(4)            -> NUM:0042
      *>   BIN  PIC X(4) "0042" BY CONTENT into PIC 9(4) COMP       -> BIN:0042
      *>   NUM  PIC X(6) "123456": 123456 truncated on the left    -> NUM:3456
      *>   NUM  PIC ZZ9.99 "  1.50": 1.50, the fraction truncated  -> NUM:0001
      *>   NUM  PIC N(4) N"0042" (national)                         -> NUM:0042
      *>   NUM  "0042", an alphanumeric literal                      -> NUM:0042
      *>   RX   returns PIC X(4) "0123" into PIC 9(4) RN            -> RN=0123
      *>   RN   returns PIC 9(4) 77 into PIC X(4) RX                -> RX=0077
      *> Each argument is passed BY CONTENT, so the caller's item is unchanged (X4=0042).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7521A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C7521A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ  USAGE OBJECT REFERENCE C7521A.
       01 X4  PIC X(4) VALUE "0042".
       01 X6  PIC X(6) VALUE "123456".
       01 NE  PIC ZZ9.99 VALUE "  1.50".
       01 NN4 PIC N(4) USAGE NATIONAL VALUE N"0042".
       01 RX  PIC X(4) VALUE "----".
       01 RN  PIC 9(4) VALUE 9999.
       PROCEDURE DIVISION.
           INVOKE C7521A "NEW" RETURNING OBJ
           INVOKE OBJ "NUM" USING BY CONTENT X4
           INVOKE OBJ "BIN" USING BY CONTENT X4
           INVOKE OBJ "NUM" USING BY CONTENT X6
           INVOKE OBJ "NUM" USING BY CONTENT NE
           INVOKE OBJ "NUM" USING BY CONTENT NN4
           INVOKE OBJ "NUM" USING BY CONTENT "0042"
           INVOKE OBJ "RX" RETURNING RN
           DISPLAY "RN=" RN
           INVOKE OBJ "RN" RETURNING RX
           DISPLAY "RX=" RX
           DISPLAY "X4=" X4
           STOP RUN.
       END PROGRAM P7521A.

       IDENTIFICATION DIVISION.
       CLASS-ID. C7521A INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. NUM.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(4).
       PROCEDURE DIVISION USING L.
           DISPLAY "NUM:" L
           MOVE 1 TO L.
       END METHOD NUM.
       METHOD-ID. BIN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(4) COMP.
       PROCEDURE DIVISION USING L.
           DISPLAY "BIN:" L.
       END METHOD BIN.
       METHOD-ID. RX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(4).
       PROCEDURE DIVISION RETURNING L.
           MOVE "0123" TO L.
       END METHOD RX.
       METHOD-ID. RN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(4).
       PROCEDURE DIVISION RETURNING L.
           MOVE 77 TO L.
       END METHOD RN.
       END OBJECT.
       END CLASS C7521A.
