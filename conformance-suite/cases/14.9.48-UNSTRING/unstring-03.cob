      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5734-unstring-count-refmod
      *> rules: [SR-14.9.48.3-5]
      *> portable: unverified
      *>---
      *> ISO 14.9.48.3 SR5: "Identifier-6 and identifier-8 shall
      *> reference integer data items". CN (2:1) is a reference
      *> modification of a numeric item, which has class and category
      *> alphanumeric (ISO 8.4.3.3.4 GR6; X3.23-1985 VI 6.27.3 SR4 with
      *> IV 4.3.8.4.4 GR5), so it is no integer data item: COBOL1651.
      *> The generated C# failed to compile before (kb/Work PB5734).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5734C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC PIC X(20) VALUE "ABCD,CDE,F".
       01 R1 PIC X(5).
       01 CN PIC 99 VALUE 77.
       PROCEDURE DIVISION.
       MAIN-PARA.
           UNSTRING SRC DELIMITED BY "," INTO R1 COUNT IN CN (2:1).
           STOP RUN.
      *>--- test
      *> id: pb5734-unstring-tallying-refmod
      *> rules: [SR-14.9.48.3-5]
      *> portable: unverified
      *>---
      *> ISO 14.9.48.3 SR5: "Identifier-6 and identifier-8 shall
      *> reference integer data items". TN (1:1) is a reference
      *> modification of a numeric item, which has class and category
      *> alphanumeric (ISO 8.4.3.3.4 GR6; X3.23-1985 VI 6.27.3 SR4 with
      *> IV 4.3.8.4.4 GR5), so it is no integer data item: COBOL1651
      *> (kb/Work PB5734).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5734D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC PIC X(20) VALUE "ABCD,CDE,F".
       01 R1 PIC X(5).
       01 TN PIC 99 VALUE 55.
       PROCEDURE DIVISION.
       MAIN-PARA.
           UNSTRING SRC DELIMITED BY "," INTO R1 TALLYING IN TN (1:1).
           STOP RUN.
      *>--- test
      *> id: pb88-unstring-count-without-delimited
      *> rules: [SR-14.9.48.3-5, SR-14.9.48.3-7]
      *> portable: unverified
      *>---
      *> ISO 14.9.48.3 SR7: "The DELIMITER IN phrase and the COUNT IN phrase may be specified only if the
      *> DELIMITED BY phrase is specified." kb/Work PB88: COBOL1651 at bind (a run-time stage before).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB88NUNSCNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(6) VALUE "ABCDEF".
       01 R PIC X(3).
       01 C PIC 99.
       PROCEDURE DIVISION.
           UNSTRING S INTO R COUNT IN C.
           STOP RUN.
      *>--- test
      *> id: pb5607-unstring-pointer-too-small
      *> rules: [SR-14.9.48.3-6]
      *> portable: unverified
      *>---
      *> ISO 14.9.48.3 SR6 (X3.23-1985 VI 6.27.3 SR5 is the same rule):
      *> "Identifier-7 shall be described as an elementary numeric
      *> integer data item of sufficient size to contain a value equal to
      *> 1 plus the size of the data item referenced by identifier-1."
      *> SRC is 12 characters long, so identifier-7 has to hold 13; P1
      *> is PIC 9 and holds at most 9. Refused at bind (COBOL1651), the
      *> sibling of the STRING pointer size rule (kb/Work PB5607).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5607C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC PIC X(12) VALUE "ABCDEFGHIJKL".
       01 R PIC X(10).
       01 P1 PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           UNSTRING SRC INTO R WITH POINTER P1.
           DISPLAY "[" R "] P1=" P1.
           STOP RUN.
      *>--- test
      *> id: pb5734-unstring-pointer-refmod
      *> rules: [SR-14.9.48.3-6]
      *> portable: unverified
      *>---
      *> ISO 14.9.48.3 SR6: "Identifier-7 shall be described as an
      *> elementary numeric integer data item". PT (2:1) is a reference
      *> modification of a numeric item, which has class and category
      *> alphanumeric (ISO 8.4.3.3.4 GR6; X3.23-1985 IV 4.3.8.4.4 GR5),
      *> so it is no integer data item: COBOL1651 (kb/Work PB5734).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5734B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC PIC X(20) VALUE "ABCD,CDE,F".
       01 R1 PIC X(5).
       01 PT PIC 99 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           UNSTRING SRC DELIMITED BY "," INTO R1 WITH POINTER PT (2:1).
           STOP RUN.
      *>--- test
      *> id: pb88-unstring-pointer-not-integer
      *> rules: [SR-14.9.48.3-6]
      *> portable: unverified
      *>---
      *> ISO 14.9.48.3 SR6: identifier-7 (the POINTER) "shall be described as an elementary numeric integer data
      *> item ... The symbol 'P' shall not be used" - a PIC 9V9 pointer is not one. kb/Work PB88: COBOL1651 at
      *> bind (a run-time stage before).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB88NUNSPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(6) VALUE "ABCDEF".
       01 R PIC X(3).
       01 P PIC 9V9 VALUE 1.
       PROCEDURE DIVISION.
           UNSTRING S DELIMITED BY "C" INTO R WITH POINTER P.
           STOP RUN.
      *>--- test
      *> id: da4_function_sending_operand
      *> rules: [SR-14.9.48.3-8, GR-14.9.48.4-3]
      *> accept: [85, 2002, 2023]
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DA4FNSENDING.
      *> DA4 - A FUNCTION-IDENTIFIER IS ADMISSIBLE IN EVERY
      *> STRING/UNSTRING *SENDING* POSITION. 14.9.43.2 AND 14.9.48.2
      *> WRITE THOSE OPERANDS AS IDENTIFIER-N, AND 8.4.3.1.2 FORMAT 1
      *> MAKES function-identifier-1 A FORMAT OF AN IDENTIFIER.
      *>
      *> ⛔ NONE OF THESE EVEN PARSED BEFORE: "no viable alternative
      *> at input 'FUNCTION'". THE REJECTION HAPPENED A WHOLE STAGE
      *> EARLIER THAN THE STRING-CONTEXT RENDERER DA2 FIXED, WHICH IS
      *> WHY DA2 COULD NOT REACH IT.
      *>
      *> ⚠ THE *INTO* PHRASES ARE DELIBERATELY NOT OPENED: 8.4.3.2.3
      *> SR1 - "A function-identifier shall not be specified as a
      *> receiving operand." ALL FOUR CHANGED POSITIONS ARE SENDING.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C PIC X VALUE "A".
       01 S PIC X(11) VALUE "ab cd ef gh".
       01 W PIC X(5) VALUE "hello".
       01 A PIC X(12) VALUE SPACES.
       01 B PIC X(12) VALUE SPACES.
       01 P1 PIC X(4) VALUE SPACES.
       01 P2 PIC X(4) VALUE SPACES.
       01 Q1 PIC X(4) VALUE SPACES.
       01 Q2 PIC X(4) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN.
      *> STRING identifier-1 - THE ORIGINAL DA4 REPRO, WITH AN
      *> ALPHANUMERIC FUNCTION (15.2 1: "IMPLICIT USAGE DISPLAY").
      *> THE FIRST VERSION SENT FUNCTION ORD(C), A NUMERIC FUNCTION,
      *> WHICH 15.2 4)-5) GIVE NO USAGE, SO 14.9.43.3 SR1 REFUSES IT
      *> (KB/WORK PB3665; pb3665-string-integer-function-sender).
           STRING FUNCTION LOWER-CASE(C) DELIMITED BY SIZE INTO A.
           DISPLAY "S1=[" A "]".
      *> STRING identifier-2 - THE DELIMITED BY OPERAND. "hello" HAS
      *> NO UPPERCASE "L", SO THE WHOLE SENDER TRANSFERS.
           STRING W DELIMITED BY FUNCTION UPPER-CASE("L") INTO B.
           DISPLAY "S2=[" B "]".
      *> UNSTRING identifier-1 - THE SOURCE.
           UNSTRING FUNCTION UPPER-CASE(S) DELIMITED BY " "
               INTO P1 P2.
           DISPLAY "U1=[" P1 "][" P2 "]".
      *> UNSTRING identifier-2 - THE DELIMITED BY OPERAND.
           UNSTRING W DELIMITED BY FUNCTION LOWER-CASE("L")
               INTO Q1 Q2.
           DISPLAY "U2=[" Q1 "][" Q2 "]".
           EXIT PROGRAM.
       END PROGRAM DA4FNSENDING.
      *>--- test
      *> id: l1c35_unstring_receiving_operands
      *> rules: [SR-14.9.48.3-9, FMT-14.9.48.2, 1985-GR-VI.6.27.4-3, 1985-GR-VI.6.27.4-19]
      *> accept: [85]
      *>---
      *> ISO §2023:14.9.48.3 SR9 — UNSTRING INTO / DELIMITER IN are receiving
      *>   operands
      *> "The data item referenced by identifier-4 is the receiving
      *>   operand for
      *> data. The data item referenced by identifier-5 is the receiving
      *>   operand
      *> for delimiters."
      *> OK  §2023:14.9.48.3 SR9  (Syntax rules)
      *> Supporting rules (cite.py --check, all OK):
      *> OK  §2023:14.9.48.4 GR11c "shall be moved into the current
      *>   receiving area
      *>     according to the rules for the MOVE statement"
      *> OK  §2023:14.9.48.4 GR11d "shall be moved into the data item
      *>   referenced by
      *>     identifier-5 according to the rules for the MOVE statement"
      *> OK  §2023:14.9.25.4 GR6 3. (cite.py labels the list item "6) 3."; it
      *>   is
      *>     GR6 d) 3.) "the sending operand is treated as if it were an
      *>     unsigned integer of category numeric"
      *> OK  §2023:14.6.8.2 GR4 "aligned by decimal point ... zero fill or
      *>     truncation on either end as required"
      *> OK  §2023:14.6.8.5 "aligned at the leftmost character position ...
      *>   with
      *>     space fill or truncation to the right, as required"
      *> OK  §2023:13.18.32.4 GR2 "the data is aligned at the rightmost
      *>   character
      *>     position"
      *> Derivation. S1 = "12,ABCDE::XY" (12 chars), DELIMITED BY "," OR
      *>   "::".
      *> Every receiver is preset so that a store is visible.
      *> N1=  12   the first area "12" (GR11c, alphanumeric) is MOVEd
      *>   into
      *>           the numeric receiver N1 PIC 9(4): a 2-digit unsigned
      *>           integer, decimal-aligned, zero-filled on the left.
      *> D1=[,  ]  delimiter "," MOVEd into D1 PIC X(3): space fill
      *>   right.
      *> J1=[ ABCDE] "ABCDE" MOVEd into J1 PIC X(6) JUSTIFIED RIGHT.
      *> D2=[:]    delimiter "::" MOVEd into D2 PIC X: truncated on
      *>   right.
      *> A1=[XY ]  "XY" (end of sender) MOVEd into A1 PIC X(3).
      *> D3=[   ]  the delimiting condition is the end of identifier-1,
      *>   so
      *>           identifier-5 is space filled (GR11d).
      *> S1=[12,ABCDE::XY] identifier-1 is the sending operand (SR8),
      *>   and
      *>           is not changed.
      *> A receiver not treated as a receiving operand of a MOVE would
      *>   show
      *> "12  " in N1, "ABCDE " in J1, or keep its preset value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C35A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S1 PIC X(12) VALUE "12,ABCDE::XY".
       01 N1 PIC 9(4) VALUE 9999.
       01 J1 PIC X(6) JUSTIFIED RIGHT VALUE "******".
       01 A1 PIC X(3) VALUE "***".
       01 D1 PIC X(3) VALUE "***".
       01 D2 PIC X VALUE "*".
       01 D3 PIC X(3) VALUE "***".
       01  N1-E PIC ZZZ9.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           UNSTRING S1 DELIMITED BY "," OR "::"
               INTO N1 DELIMITER IN D1
                    J1 DELIMITER IN D2
                    A1 DELIMITER IN D3
           END-UNSTRING
           MOVE N1 TO N1-E
           DISPLAY "N1=" N1-E
           DISPLAY "D1=[" D1 "]"
           DISPLAY "J1=[" J1 "]"
           DISPLAY "D2=[" D2 "]"
           DISPLAY "A1=[" A1 "]"
           DISPLAY "D3=[" D3 "]"
           DISPLAY "S1=[" S1 "]"
           EXIT PROGRAM.
       END PROGRAM L1C35A.
