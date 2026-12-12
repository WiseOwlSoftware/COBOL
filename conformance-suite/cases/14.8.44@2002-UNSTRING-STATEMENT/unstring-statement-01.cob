      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2_unstring_overflow_conditions
      *> rules: [2002-GR-14.8.44.3-15]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.44.3 GR15 - "Either of the following situations
      *>   causes an overflow condition": a) "the value in the data item
      *>   referenced by identifier-7 is less than 1 or greater than the
      *>   number of character positions described for the data item
      *>   referenced by identifier-1"; b) "all receiving areas have been
      *>   acted upon, and the data item referenced by identifier-1
      *>   contains characters that have not been examined".
      *> The observable consequence is GR16a ("The UNSTRING operation is
      *>   terminated") and GR16c (ON OVERFLOW runs); when neither
      *>   situation arises GR17 runs NOT ON OVERFLOW. The pointer moves
      *>   by the characters examined (GR13) and TALLYING counts the
      *>   receivers accessed (GR14).
      *> Legs (S = "AB,CD,EF,G", 10 positions):
      *>   A0  pointer 0       -> GR15a, nothing moved, P and T unchanged.
      *>   A11 pointer 11 > 10 -> GR15a, nothing moved.
      *>   A10 pointer 10 = 10 -> not GR15a: "G" moved, P 11, NOT ON.
      *>   B   two receivers, "EF,G" left unexamined -> GR15b, P 7, T 2.
      *>   B2  "AB,CD," into two receivers: the trailing delimiter is
      *>       examined, nothing is left -> no overflow, P 7, NOT ON.
      *>   B3  "AB,CD" into two receivers: exhausted -> no overflow, P 6.
      *> Each leg can fail: an off-by-one bound in GR15a flips A10 or
      *>   A11; a move before the bound check alters R1 in A0/A11; a test
      *>   of "receivers exhausted" alone (not unexamined characters)
      *>   flips B2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2UNS02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S  PIC X(10) VALUE "AB,CD,EF,G".
       01 S2 PIC X(6)  VALUE "AB,CD,".
       01 S3 PIC X(5)  VALUE "AB,CD".
       01 R1 PIC X(4).
       01 R2 PIC X(4).
       01 P  PIC 99.
       01 T  PIC 99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "####" TO R1 MOVE 0 TO P MOVE 0 TO T
           UNSTRING S DELIMITED BY "," INTO R1
               WITH POINTER P TALLYING IN T
               ON OVERFLOW DISPLAY "A0 OVF " P " " T " [" R1 "]"
               NOT ON OVERFLOW DISPLAY "A0 NOOVF"
           END-UNSTRING
           MOVE "####" TO R1 MOVE 11 TO P MOVE 0 TO T
           UNSTRING S DELIMITED BY "," INTO R1
               WITH POINTER P TALLYING IN T
               ON OVERFLOW DISPLAY "A11 OVF " P " " T " [" R1 "]"
               NOT ON OVERFLOW DISPLAY "A11 NOOVF"
           END-UNSTRING
           MOVE "####" TO R1 MOVE 10 TO P MOVE 0 TO T
           UNSTRING S DELIMITED BY "," INTO R1
               WITH POINTER P TALLYING IN T
               ON OVERFLOW DISPLAY "A10 OVF"
               NOT ON OVERFLOW
                   DISPLAY "A10 NOOVF " P " " T " [" R1 "]"
           END-UNSTRING
           MOVE "####" TO R1 R2 MOVE 1 TO P MOVE 0 TO T
           UNSTRING S DELIMITED BY "," INTO R1 R2
               WITH POINTER P TALLYING IN T
               ON OVERFLOW
                   DISPLAY "B OVF " P " " T " [" R1 "][" R2 "]"
               NOT ON OVERFLOW DISPLAY "B NOOVF"
           END-UNSTRING
           MOVE "####" TO R1 R2 MOVE 1 TO P MOVE 0 TO T
           UNSTRING S2 DELIMITED BY "," INTO R1 R2
               WITH POINTER P TALLYING IN T
               ON OVERFLOW DISPLAY "B2 OVF"
               NOT ON OVERFLOW
                   DISPLAY "B2 NOOVF " P " " T " [" R1 "][" R2 "]"
           END-UNSTRING
           MOVE "####" TO R1 R2 MOVE 1 TO P MOVE 0 TO T
           UNSTRING S3 DELIMITED BY "," INTO R1 R2
               WITH POINTER P TALLYING IN T
               ON OVERFLOW DISPLAY "B3 OVF"
               NOT ON OVERFLOW
                   DISPLAY "B3 NOOVF " P " " T " [" R1 "][" R2 "]"
           END-UNSTRING
           GOBACK.
       END PROGRAM G2UNS02.
      *>--- test
      *> id: pb5816_unstring_zero_length_sender_terminates
      *> rules: [2002-GR-14.8.44.3-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB5816 - §2002:14.8.44.3 GR2: "If the data item referenced by identifier-1 is a zero-length item, execution of the
      *> UNSTRING statement terminates immediately" (§2023:14.9.48.4 GR2 the same), ahead of GR15a's overflow test, so legs A and
      *> C run neither ON OVERFLOW nor NOT ON OVERFLOW and leave WX and the pointer untouched. Leg B (WC = 1, pointer 2
      *> past the size 1) is the overflow of GR15a. The COBOL-85 twin of this program is pb5816_unstring_zero_length_sender_overflow.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5816B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WX PIC X(3) VALUE "QQQ".
       01 WP PIC 99 VALUE 1.
       01 WC PIC 9 VALUE 0.
       01 OG.
          05 OE PIC X OCCURS 0 TO 8 DEPENDING ON WC.
       PROCEDURE DIVISION.
       P0.
           UNSTRING OG INTO WX WITH POINTER WP
               ON OVERFLOW DISPLAY "A OVERFLOW"
               NOT ON OVERFLOW DISPLAY "A NO OVERFLOW"
           END-UNSTRING.
           DISPLAY "A X=[" WX "] P=" WP.
           UNSTRING OG INTO WX
               ON OVERFLOW DISPLAY "C OVERFLOW"
               NOT ON OVERFLOW DISPLAY "C NO OVERFLOW"
           END-UNSTRING.
           DISPLAY "C X=[" WX "]".
           MOVE 1 TO WC. MOVE "Z" TO OE (1). MOVE 2 TO WP.
           UNSTRING OG INTO WX WITH POINTER WP
               ON OVERFLOW DISPLAY "B OVERFLOW"
               NOT ON OVERFLOW DISPLAY "B NO OVERFLOW"
           END-UNSTRING.
           DISPLAY "B X=[" WX "] P=" WP.
           GOBACK.
       END PROGRAM PB5816B.
      *>--- test
      *> id: pb5615-alphabetic-operands-2002
      *> rules: [2002-SR-14.8.4.2-1, 2002-SR-14.8.44.2-2, 2002-AR-15.75.2-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB5615 - §2002:8.5.2.1: "An alphabetic data item may be
      *>   specified wherever an elementary alphanumeric data item is
      *>   permitted as an operand." Three rules name the alphanumeric
      *>   operand and none prohibits an alphabetic one at COBOL-2002:
      *>   §2002:14.8.4.2 SR1 "Identifier-1 shall be defined as an
      *>   alphanumeric, national, or program-pointer data item" (CALL NM,
      *>   NM PIC A naming a program that does not exist, so the ON
      *>   EXCEPTION phrase runs: NOT-FOUND); §2002:14.8.44.2 SR2
      *>   "Identifier-1, identifier-2, identifier-3, and identifier-5
      *>   shall reference data items of category alphanumeric or
      *>   national" (UNSTRING NM DELIMITED BY "S" INTO P1 P2 splits
      *>   NOSUCHPG at the S: "NO" then "UCHPG"); §2002:15.75.2 AR1
      *>   "Argument-1 shall be an alphanumeric or national literal or a
      *>   data item of class alphanumeric or national" (TEST-NUMVAL of
      *>   the PIC A item ABC: the first character is invalid, so 1).
      *>   Expected: NOT-FOUND, NO  |UCHPG, 1. It fails if any of the
      *>   three operands is refused. COBOL-2014 withdrew the sentence
      *>   (§2014:E.2): the diagnostics file
      *>   pb5615-alphabetic-operands-refused refuses the source there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5615OP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NM  PIC A(8) VALUE "NOSUCHPG".
       01  TV  PIC A(3) VALUE "ABC".
       01  P1  PIC X(4).
       01  P2  PIC X(5).
       01  N   PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL NM
               ON EXCEPTION DISPLAY "NOT-FOUND"
               NOT ON EXCEPTION DISPLAY "FOUND"
           END-CALL
           UNSTRING NM DELIMITED BY "S" INTO P1 P2
           DISPLAY P1 "|" P2
           MOVE FUNCTION TEST-NUMVAL (TV) TO N
           DISPLAY N
           GOBACK.
       END PROGRAM PB5615OP.
      *>--- test
      *> id: g2_unstring_receiving_operands
      *> rules: [2002-SR-14.8.44.2-7, 2002-SR-14.8.44.2-9]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.44.2 SR7 - "The DELIMITER IN phrase and the COUNT
      *>   IN phrase may be specified only if the DELIMITED BY phrase is
      *>   specified": the granted form is written here, both phrases
      *>   together (lines U1-U3) and each alone (line U4), always with
      *>   DELIMITED BY, and the program compiles and runs.
      *> §2002:14.8.44.2 SR9 - "The data item referenced by identifier-4
      *>   is the receiving operand for data. The data item referenced
      *>   by identifier-5 is the receiving operand for delimiters": the
      *>   INTO items receive the isolated data and the DELIMITER IN
      *>   items the delimiter, in working storage and in the record of
      *>   an input CD (the CD leg, line C1).
      *> The values follow from §2002:14.8.44.3 GR11c (data moved by the
      *>   rules for MOVE: alphanumeric, left-justified, space-padded),
      *>   GR11d (the delimiter is moved to identifier-5; at the end of
      *>   identifier-1 identifier-5 is space filled) and GR11e (COUNT IN
      *>   receives the characters examined, excluding the delimiter).
      *> Each leg can fail: a refusal of the granted phrases fails the
      *>   compile; a swap of the two receiving roles puts a delimiter in
      *>   R1 or a data character in D1; a delimiter counted in the COUNT
      *>   would give 04 instead of 03; a D3 left at "#" shows the end of
      *>   sender not space filling identifier-5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2UNS01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC  PIC X(10) VALUE "ABC,DE;FGH".
       01 SRC2 PIC X(6)  VALUE "AB,CDE".
       01 R1 PIC X(4) VALUE "####".
       01 R2 PIC X(4) VALUE "####".
       01 R3 PIC X(4) VALUE "####".
       01 R4 PIC X(4) VALUE "####".
       01 R5 PIC X(4) VALUE "####".
       01 R6 PIC X(4) VALUE "####".
       01 D1 PIC X VALUE "#".
       01 D2 PIC X VALUE "#".
       01 D3 PIC X VALUE "#".
       01 D5 PIC X VALUE "#".
       01 C1 PIC 99 VALUE 99.
       01 C2 PIC 99 VALUE 99.
       01 C3 PIC 99 VALUE 99.
       01 C4 PIC 99 VALUE 99.
       COMMUNICATION SECTION.
       CD CIN FOR INPUT
           SYMBOLIC QUEUE IS QN
           MESSAGE COUNT IS MC.
       01 CREC.
          02 CR1 PIC X(4).
          02 CD1 PIC X.
          02 CC1 PIC 99.
          02 CR2 PIC X(4).
          02 CC2 PIC 99.
          02 FILLER PIC X(74).
       PROCEDURE DIVISION.
       MAIN-PARA.
      *> U1-U3: both phrases on every receiver.
           UNSTRING SRC DELIMITED BY "," OR ";"
               INTO R1 DELIMITER IN D1 COUNT IN C1
                    R2 DELIMITER IN D2 COUNT IN C2
                    R3 DELIMITER IN D3 COUNT IN C3
           END-UNSTRING
           DISPLAY "U1 [" R1 "][" D1 "][" C1 "]"
           DISPLAY "U2 [" R2 "][" D2 "][" C2 "]"
           DISPLAY "U3 [" R3 "][" D3 "][" C3 "]"
      *> U4: COUNT IN alone, DELIMITER IN alone, neither.
           UNSTRING SRC DELIMITED BY "," OR ";"
               INTO R4 COUNT IN C4
                    R5 DELIMITER IN D5
                    R6
           END-UNSTRING
           DISPLAY "U4 [" R4 "][" C4 "][" R5 "][" D5 "][" R6 "]"
      *> C1: identifier-4, identifier-5 and identifier-6 in a CD record.
           UNSTRING SRC2 DELIMITED BY ","
               INTO CR1 DELIMITER IN CD1 COUNT IN CC1
                    CR2 COUNT IN CC2
           END-UNSTRING
           DISPLAY "C1 [" CR1 "][" CD1 "][" CC1 "][" CR2 "][" CC2 "]"
           GOBACK.
       END PROGRAM G2UNS01.
