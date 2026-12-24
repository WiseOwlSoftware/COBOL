      *>--- conformance-case
      *> id: g2-byte-length-argument-kinds
      *> rules: [2002-AR-15.12.2-1, 2002-RV-15.12.3-1,
      *>    2002-RV-15.12.3-3, 2002-RV-15.12.3-4]
      *> accept: [2002]
      *> requires: [A.3-22, communication-facility-removed-2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.12.2 AR1: "Argument-1 shall be an alphanumeric or
      *> national literal, a based entry, a type-name, or a data item
      *> of any class or category." §2002:15.12.3 RV1: the value "is
      *> the length of argument-1 in number of bytes". How many bytes
      *> a character takes is the implementor's, so CA and CN hold
      *> the length of one alphanumeric and of one national
      *> character, and every other length is a number of those:
      *> S9(5) has 5 characters, 6 with SIGN LEADING SEPARATE, ZZ9.99
      *> has 6, the record area of an input communication description
      *> 87, its date, text length and message count 6, 4 and 6
      *> (§2002:A.1.2.3 GR2). The size of an index, a pointer, an
      *> object reference and a floating-point item is the
      *> implementor's: more than zero.
      *> RV4: "When argument-1 does not occupy an integral number of
      *> bytes, the returned value is rounded to the next larger
      *> integer value." One bit has the length 1 and not 0. RV3:
      *> "The returned value shall include the number of implicit
      *> filler positions, if any, in argument-1." In F-G a bit, a
      *> character and a bit: filler completes each of the two bits
      *> (§2002:8.5.1.5.3), so the group has at least two bytes more
      *> than its one character.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2BYL01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CA       PIC 9(4).
       01  CN       PIC 9(4).
       01  T-REC IS TYPEDEF.
           05 T-A PIC X(3).
           05 T-B PIC 9(4).
       01  B-REC BASED.
           05 B-A PIC X(7).
           05 B-N PIC N(2).
       01  W-X      PIC X(9).
       01  W-ALPHA  PIC A(4).
       01  W-NUM    PIC S9(5).
       01  W-NUMSEP PIC S9(5) SIGN LEADING SEPARATE.
       01  W-NE     PIC ZZ9.99.
       01  W-N      PIC N(3).
       01  W-BOOL   PIC 1(4).
       01  W-BIT1   PIC 1 USAGE BIT.
       01  F-G.
           05 F-B1  PIC 1 USAGE BIT.
           05 F-A1  PIC X.
           05 F-B2  PIC 1 USAGE BIT.
       01  W-PTR    USAGE POINTER.
       01  W-IDX    USAGE INDEX.
       01  W-OBJ    USAGE OBJECT REFERENCE.
       01  W-FLT    USAGE FLOAT-LONG.
       COMMUNICATION SECTION.
       CD  CDIN FOR INPUT.
       01  IN-REC.
           05 IN-Q  PIC X(12).
           05 IN-R  PIC X(75).
       CD  CDIN2 FOR INPUT
           MESSAGE DATE IS IN-MDATE
           TEXT LENGTH IS IN-LEN
           MESSAGE COUNT IS IN-COUNT.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION BYTE-LENGTH ("A") TO CA
           MOVE FUNCTION BYTE-LENGTH (N"A") TO CN
           IF CA > 0 AND CN >= CA
               DISPLAY "ONE CHARACTER OK"
           ELSE
               DISPLAY "ONE CHARACTER WRONG"
           END-IF
           IF FUNCTION BYTE-LENGTH ("ABCDE") = 5 * CA
               DISPLAY "ALPHANUMERIC LITERAL OK"
           ELSE
               DISPLAY "ALPHANUMERIC LITERAL WRONG"
           END-IF
           IF FUNCTION BYTE-LENGTH (N"AB") = 2 * CN
               DISPLAY "NATIONAL LITERAL OK"
           ELSE
               DISPLAY "NATIONAL LITERAL WRONG"
           END-IF
           IF FUNCTION BYTE-LENGTH (T-REC) = 7 * CA
               DISPLAY "TYPE-NAME OK"
           ELSE
               DISPLAY "TYPE-NAME WRONG"
           END-IF
           IF FUNCTION BYTE-LENGTH (B-REC) = 7 * CA + 2 * CN
               DISPLAY "BASED ENTRY OK"
           ELSE
               DISPLAY "BASED ENTRY WRONG"
           END-IF
           IF FUNCTION BYTE-LENGTH (W-X) = 9 * CA
               DISPLAY "ALPHANUMERIC ITEM OK"
           ELSE
               DISPLAY "ALPHANUMERIC ITEM WRONG"
           END-IF
           IF FUNCTION BYTE-LENGTH (W-ALPHA) = 4 * CA
               DISPLAY "ALPHABETIC ITEM OK"
           ELSE
               DISPLAY "ALPHABETIC ITEM WRONG"
           END-IF
           IF FUNCTION BYTE-LENGTH (W-NUM) = 5 * CA
               DISPLAY "NUMERIC ITEM OK"
           ELSE
               DISPLAY "NUMERIC ITEM WRONG"
           END-IF
           IF FUNCTION BYTE-LENGTH (W-NUMSEP) = 6 * CA
               DISPLAY "SEPARATE SIGN OK"
           ELSE
               DISPLAY "SEPARATE SIGN WRONG"
           END-IF
           IF FUNCTION BYTE-LENGTH (W-NE) = 6 * CA
               DISPLAY "NUMERIC-EDITED ITEM OK"
           ELSE
               DISPLAY "NUMERIC-EDITED ITEM WRONG"
           END-IF
           IF FUNCTION BYTE-LENGTH (W-N) = 3 * CN
               DISPLAY "NATIONAL ITEM OK"
           ELSE
               DISPLAY "NATIONAL ITEM WRONG"
           END-IF
           IF FUNCTION BYTE-LENGTH (W-BOOL) = 4 * CA
               DISPLAY "BOOLEAN ITEM OK"
           ELSE
               DISPLAY "BOOLEAN ITEM WRONG"
           END-IF
           IF FUNCTION BYTE-LENGTH (IN-REC) = 87 * CA
               DISPLAY "CD RECORD OK"
           ELSE
               DISPLAY "CD RECORD WRONG"
           END-IF
           IF FUNCTION BYTE-LENGTH (IN-Q) = 12 * CA
               DISPLAY "CD FIELD OK"
           ELSE
               DISPLAY "CD FIELD WRONG"
           END-IF
           IF FUNCTION BYTE-LENGTH (IN-MDATE) = 6 * CA
               DISPLAY "CD DATE OK"
           ELSE
               DISPLAY "CD DATE WRONG"
           END-IF
           IF FUNCTION BYTE-LENGTH (IN-LEN) = 4 * CA
               DISPLAY "CD TEXT LENGTH OK"
           ELSE
               DISPLAY "CD TEXT LENGTH WRONG"
           END-IF
           IF FUNCTION BYTE-LENGTH (IN-COUNT) = 6 * CA
               DISPLAY "CD MESSAGE COUNT OK"
           ELSE
               DISPLAY "CD MESSAGE COUNT WRONG"
           END-IF
           IF FUNCTION BYTE-LENGTH (W-PTR) > 0 AND FUNCTION
                  BYTE-LENGTH (W-IDX) > 0 AND FUNCTION BYTE-LENGTH
                  (W-OBJ) > 0 AND FUNCTION BYTE-LENGTH (W-FLT) > 0
               DISPLAY "IMPLEMENTOR SIZES OK"
           ELSE
               DISPLAY "IMPLEMENTOR SIZES WRONG"
           END-IF
           IF FUNCTION BYTE-LENGTH (W-BIT1) = 1
               DISPLAY "ONE BIT OK"
           ELSE
               DISPLAY "ONE BIT WRONG"
           END-IF
           IF FUNCTION BYTE-LENGTH (F-G) >= CA + 2
               DISPLAY "FILLER OK"
           ELSE
               DISPLAY "FILLER WRONG"
           END-IF
           STOP RUN.
