*>--- conformance-case
*> id: pb7201_figurative_national_any_length
*> rules: [GR-8.3.3.6.4-1, GR-8.3.3.6.4-2, GR-8.3.3.6.4-6, GR-8.3.3.6.4-7,
*>    2014-GR-13.18.2.3-1]
*> accept: {from: 2014}
*> source-format: free
*> portable: unverified
*>---
*> NOT PORTABLE: legs 1-7 DISPLAY PIC N data; national-to-device conversion is implementor-defined (§2023:14.9.11.4 GR1).
      *> kb/Work PB7201 - a figurative constant MOVEd into an ANY LENGTH national formal parameter is a national value
      *> repeated to the length of the argument.
      *> ISO 8.3.3.6.4 GR1: "When a figurative constant is used in a context requiring national characters, the
      *>   figurative constant represents a national character value."  (cite.py --check: OK GR1; the same text is §2014:8.3.1.2.5.3 GR1, OK)
      *> GR7: "If the context of the figurative constant requires national characters, the national program
      *>   collating sequence is used; otherwise, the alphanumeric program collating sequence is used."
      *>   (cite.py --check: OK GR7; GR6 says the same of HIGH-VALUE)
      *> GR2: "the string of characters is repeated character by character until the size of the resultant string
      *>   is greater than or equal to the number of character positions in the associated data item"
      *>   (cite.py --check: OK GR2); the formal's length is its argument's, three positions here.
      *> The alphanumeric sequence AL orders "B" first and the national one NAL orders "C" first, so LOW-VALUE is
      *> "B" in an alphanumeric context and "C" in a national one.
      *> WHY EACH LEG CAN FAIL:
      *>  1 - MOVE LOW-VALUE to the PIC N ANY LENGTH formal: "CCC". The alphanumeric fill gives "BBB".
      *>  2 - INITIALIZE the formal REPLACING NATIONAL DATA BY LOW-VALUE: "CCC".
      *>  3 - MOVE HIGH-VALUE: every position equal to HIGH-VALUE in the national relation the callee makes.
      *>  4/5/6 - SPACE, ZERO, QUOTE: three national spaces, "000", three quotation marks.
      *>  7 - ALL "xy": "xyx", repeated and truncated on the right to the argument's length (GR2).
      *>  X - the alphanumeric control, a PIC X ANY LENGTH formal sent LOW-VALUE: "BBB".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7201ANY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X
           PROGRAM COLLATING SEQUENCE FOR ALPHANUMERIC IS AL
                                      FOR NATIONAL IS NAL.
       SPECIAL-NAMES.
           ALPHABET AL IS "B" "A" "C"
           ALPHABET NAL FOR NATIONAL IS N"CAB".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC N(3).
       01 AX PIC X(3).
       01 K PIC 9.
       PROCEDURE DIVISION.
           PERFORM VARYING K FROM 1 BY 1 UNTIL K > 7
              MOVE N"qqq" TO A
              CALL "PB7201ANYN" USING K A
              DISPLAY K "=[" A "]"
           END-PERFORM.
           MOVE "qqq" TO AX.
           CALL "PB7201ANYX" USING AX.
           DISPLAY "X=[" AX "]".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7201ANYN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 K PIC 9.
       01 P PIC N ANY LENGTH.
       PROCEDURE DIVISION USING K P.
           EVALUATE K
              WHEN 1 MOVE LOW-VALUE TO P
              WHEN 2 INITIALIZE P REPLACING NATIONAL DATA BY LOW-VALUE
              WHEN 3 MOVE HIGH-VALUE TO P
                     IF P = HIGH-VALUE MOVE N"HHH" TO P END-IF
              WHEN 4 MOVE SPACE TO P
              WHEN 5 MOVE ZERO TO P
              WHEN 6 MOVE QUOTE TO P
              WHEN 7 MOVE ALL "xy" TO P
           END-EVALUATE.
           GOBACK.
       END PROGRAM PB7201ANYN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7201ANYX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X ANY LENGTH.
       PROCEDURE DIVISION USING P.
           MOVE LOW-VALUE TO P.
           GOBACK.
       END PROGRAM PB7201ANYX.
       END PROGRAM PB7201ANY.
