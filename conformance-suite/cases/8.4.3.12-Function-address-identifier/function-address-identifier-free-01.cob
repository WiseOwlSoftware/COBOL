*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1416_function_address_subscripted_identifier
*> rules: [FMT-8.4.3.12.2]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB1416 - ADDRESS OF FUNCTION identifier-1 with a SUBSCRIPTED or REFERENCE-MODIFIED identifier-1.
      *>
      *> THE RULE. ISO/IEC 1989:2023 8.4.3.12.2 prints the function-address-identifier as
      *> `ADDRESS OF FUNCTION { function-prototype-name-1 | identifier-1 }` (ADDRESS and FUNCTION underlined, OF not),
      *> and 8.4.3.1.3 SR1 makes identifier-1 "any of the formats for an identifier" - so WS-NAME (2) and
      *> WS-LONG (3:7) are legal. The lexer used to type the '(' after `FUNCTION <word>` as the intrinsic
      *> ARGUMENT-list paren (8.4.3.2.3 SR6), which no subscript can take, and the subscripted form died COBOL0001.
      *> 8.4.3.12.4 GR1 a) takes the function from "the content of the data item referenced by identifier-1".
      *>
      *> EXPECTED OUTPUT, line by line (PB1416F is the function; FPREF is its address through the prototype arm,
      *> 8.4.3.12.4 GR1 b), and every identifier-1 below holds the text "PB1416F"):
      *>   SUBSCRIPT-OK   WS-NAME (2) = "PB1416F"
      *>   NO-OF-OK       ADDRESS FUNCTION WS-NAME (N), OF omitted, N = 2
      *>   REFMOD-OK      WS-LONG (3:7) = "PB1416F" (WS-LONG is "XXPB1416FXX")
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB1416F.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-RES PIC S9(9).
       PROCEDURE DIVISION RETURNING L-RES.
           MOVE 7 TO L-RES
           GOBACK.
       END FUNCTION PB1416F.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1416M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB1416F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FP USAGE FUNCTION-POINTER TO PB1416F.
       01 FPREF USAGE FUNCTION-POINTER TO PB1416F.
       01 N PIC 9 VALUE 2.
       01 WS-NAMES.
          05 WS-NAME PIC X(7) OCCURS 2.
       01 WS-LONG PIC X(11) VALUE "XXPB1416FXX".
       PROCEDURE DIVISION.
       MAIN.
           MOVE "PB1416F" TO WS-NAME (2)
           SET FPREF TO ADDRESS OF FUNCTION PB1416F
           SET FP TO ADDRESS OF FUNCTION WS-NAME(2)
           IF FP = FPREF
               DISPLAY "SUBSCRIPT-OK"
           ELSE
               DISPLAY "SUBSCRIPT-BAD"
           END-IF
           SET FP TO NULL
           SET FP TO ADDRESS FUNCTION WS-NAME (N)
           IF FP = FPREF
               DISPLAY "NO-OF-OK"
           ELSE
               DISPLAY "NO-OF-BAD"
           END-IF
           SET FP TO NULL
           SET FP TO ADDRESS OF FUNCTION WS-LONG (3:7)
           IF FP = FPREF
               DISPLAY "REFMOD-OK"
           ELSE
               DISPLAY "REFMOD-BAD"
           END-IF
           GOBACK.
       END PROGRAM PB1416M.
*>--- test
*> id: pb452-set-function-pointer-signature
*> rules: [GR-8.4.3.12.4-3, SR-14.9.39.3-20, GR-14.9.39.4-14]
*> portable: unverified
*>---
*> ISO 1989:2023 14.9.39.3 SR20, last sentence - "The function-prototypes associated with identifier-12 and
*> identifier-13 shall have the same signature." FPD is restricted to NSDBL (one USING formal) and FPZ to
*> NSZERO (none), so neither the pointer-to-pointer copy nor the ADDRESS OF FUNCTION sender conforms.
*> COBOL1959 (the one code SR20 and SR22 share - kb/Work PB817). kb/Work PB452.
IDENTIFICATION DIVISION.
FUNCTION-ID. NSDBL.
DATA DIVISION.
LINKAGE SECTION.
01 L-ARG PIC S9(4).
01 L-RES PIC S9(9).
PROCEDURE DIVISION USING L-ARG RETURNING L-RES.
    COMPUTE L-RES = L-ARG * 2
    GOBACK.
END FUNCTION NSDBL.
IDENTIFICATION DIVISION.
FUNCTION-ID. NSZERO.
DATA DIVISION.
LINKAGE SECTION.
01 L-RES PIC S9(9).
PROCEDURE DIVISION RETURNING L-RES.
    MOVE 0 TO L-RES
    GOBACK.
END FUNCTION NSZERO.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGFP04.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION NSDBL
    FUNCTION NSZERO.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 FPD USAGE FUNCTION-POINTER TO NSDBL.
01 FPZ USAGE FUNCTION-POINTER TO NSZERO.
PROCEDURE DIVISION.
MAIN.
    SET FPD TO FPZ
    STOP RUN.
END PROGRAM NEGFP04.
*>--- test
*> id: pb1417-function-address-alphabetic-operand
*> rules: [SR-8.4.3.12.3-1]
*> portable: unverified
*>---
      *> kb/Work PB1417 — the negative twin of 2014/pb1417_function_address_identifier_operands. §2023:8.4.3.12.3 SR1
      *> "Identifier-1 shall be of category alphanumeric or national": a PIC A item is category ALPHABETIC (§2023:8.5.2.1
      *> Table 2 lists alphabetic as its own category), outside SR1's list, though the storage model folds it into
      *> alphanumeric. The raw category test accepted it and located the function named by its content; the shared
      *> predicate ItemCategory.IsAlphanumericOrNational refuses it.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PBNEGFUN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-RES PIC S9(9).
       PROCEDURE DIVISION RETURNING L-RES.
           MOVE 7 TO L-RES
           GOBACK.
       END FUNCTION PBNEGFUN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1417N1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PBNEGFUN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FP USAGE FUNCTION-POINTER TO PBNEGFUN.
       01 AB PIC A(8) VALUE "PBNEGFUN".
       PROCEDURE DIVISION.
       MAIN.
           SET FP TO ADDRESS OF FUNCTION AB
           STOP RUN.
       END PROGRAM PB1417N1.
*>--- test
*> id: pb1417_function_address_identifier_operands
*> rules: [SR-8.4.3.12.3-1, FMT-8.4.3.12.2]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB1417 — ISO/IEC 1989:2023 §2023:8.4.3.12.3 SR1: "Identifier-1 shall be of category alphanumeric or
      *> national" (the function-address-identifier, ADDRESS OF FUNCTION { function-prototype-name-1 | identifier-1 }).
      *> The screen read the item's own PICTURE category, which a GROUP does not have, so an alphanumeric or national
      *> GROUP item — and a reference-modified slice of one — was refused as "category (none)". What the standard says:
      *>   §2023:8.5.2.1          "an alphanumeric group item has class and category alphanumeric" (and a national group
      *>                     item class and category national) — so a group is admissible as identifier-1.
      *>   §2023:8.4.3.3.4 GR6    the unique data item a reference modifier creates has "the same class, category, and usage
      *>                     as that defined for identifier-1" — so GRP(1:7) and NAMES(8:7) are alphanumeric too.
      *>   §2023:8.4.3.1.3 SR1    identifier is defined recursively: identifier-1 "may be any of the formats for an
      *>                     identifier", so a function-identifier of category alphanumeric is identifier-1 as well.
      *>   §2023:8.4.3.12.4 GR1a the function is the one named by "the content of the data item referenced by
      *>                     identifier-1" — for a group, its character image.
      *> A reference to the function named by every spelling must equal the address of the function itself (FPREF, the
      *> prototype arm of the same identifier, §2023:8.4.3.12.4 GR1b), which is what each IF below tests.
      *> EXPECTED OUTPUT, derived line by line (PB1417F is the function; every name below spells it):
      *>   GROUP-OK    GRP is G1 "PB1" + G2 "417F" = "PB1417F"
      *>   NATGRP-OK   NG is a GROUP-USAGE NATIONAL group, N(3) "PB1" + N(4) "417F" = national "PB1417F" (§2023:13.18.29.4 GR2)
      *>   REFMOD-OK   NAMES is two PIC X(7) occurrences of "PB1417F", so NAMES(8:7) is the second occurrence's seven
      *>               characters (a reference-modified GROUP is an elementary alphanumeric item, §2023:8.4.3.3.4 GR6)
      *>   FUNC-OK     FUNCTION TRIM(PAD) removes PAD's leading and trailing spaces (§2023:15.96): "PB1417F"
      *>   FOLD-OK     FUNCTION UPPER-CASE("pb1417f") is "PB1417F"
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB1417F.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-RES PIC S9(9).
       PROCEDURE DIVISION RETURNING L-RES.
           MOVE 7 TO L-RES
           GOBACK.
       END FUNCTION PB1417F.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1417M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB1417F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FP USAGE FUNCTION-POINTER TO PB1417F.
       01 FPREF USAGE FUNCTION-POINTER TO PB1417F.
       01 GRP.
          05 G1 PIC X(3) VALUE "PB1".
          05 G2 PIC X(4) VALUE "417F".
       01 NG GROUP-USAGE NATIONAL.
          05 N1 PIC N(3) VALUE N"PB1".
          05 N2 PIC N(4) VALUE N"417F".
       01 NAMES.
          05 WS-NAME PIC X(7) OCCURS 2 VALUE "PB1417F".
       01 PAD PIC X(10) VALUE "  PB1417F ".
       PROCEDURE DIVISION.
       MAIN.
           SET FPREF TO ADDRESS OF FUNCTION PB1417F
           SET FP TO ADDRESS OF FUNCTION GRP
           IF FP = FPREF
               DISPLAY "GROUP-OK"
           ELSE
               DISPLAY "GROUP-BAD"
           END-IF
           SET FP TO NULL
           SET FP TO ADDRESS OF FUNCTION NG
           IF FP = FPREF
               DISPLAY "NATGRP-OK"
           ELSE
               DISPLAY "NATGRP-BAD"
           END-IF
           SET FP TO NULL
           SET FP TO ADDRESS OF FUNCTION NAMES(8:7)
           IF FP = FPREF
               DISPLAY "REFMOD-OK"
           ELSE
               DISPLAY "REFMOD-BAD"
           END-IF
           SET FP TO NULL
           SET FP TO ADDRESS OF FUNCTION FUNCTION TRIM(PAD)
           IF FP = FPREF
               DISPLAY "FUNC-OK"
           ELSE
               DISPLAY "FUNC-BAD"
           END-IF
           SET FP TO NULL
           SET FP TO ADDRESS OF FUNCTION FUNCTION UPPER-CASE("pb1417f")
           IF FP = FPREF
               DISPLAY "FOLD-OK"
           ELSE
               DISPLAY "FOLD-BAD"
           END-IF
           GOBACK.
       END PROGRAM PB1417M.
*>--- test
*> id: pb452-function-address-operand
*> rules: [SR-8.4.3.12.3-1, SR-8.4.3.12.3-2, SR-14.9.39.3-20]
*> portable: unverified
*>---
*> ISO 1989:2023 8.4.3.12.3 SR1 - "Identifier-1 shall be of category alphanumeric or national." The braced
*> operand of ADDRESS OF FUNCTION is `function-prototype-name-1 | identifier-1` and nothing else (measured on
*> the printed folio 141: unlike 8.4.3.13's PROGRAM twin there is no literal-1 arm), so a NUMERIC identifier
*> names no function. COBOL1960. kb/Work PB452.
IDENTIFICATION DIVISION.
FUNCTION-ID. NAODBL.
DATA DIVISION.
LINKAGE SECTION.
01 L-ARG PIC S9(4).
01 L-RES PIC S9(9).
PROCEDURE DIVISION USING L-ARG RETURNING L-RES.
    COMPUTE L-RES = L-ARG * 2
    GOBACK.
END FUNCTION NAODBL.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGFP05.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION NAODBL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 FPD USAGE FUNCTION-POINTER TO NAODBL.
01 WS-N PIC 9(4).
PROCEDURE DIVISION.
MAIN.
    SET FPD TO ADDRESS OF FUNCTION WS-N
    STOP RUN.
END PROGRAM NEGFP05.
