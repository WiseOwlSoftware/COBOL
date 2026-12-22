      *>--- conformance-case
      *> id: pb7800_address_of_function_prototype_word
      *> rules: [GR-8.4.3.12.4-1, GR-8.4.3.12.4-2,
      *>    2014-GR-8.4.2.12.3-1, 2014-GR-8.4.2.12.3-2]
      *> accept: {from: 2014}
      *> requires: [A.4.12]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:8.4.3.12.4 GR1 (the same at
      *> §2014:8.4.2.12.3 GR1): "Identifier-1 shall reference a
      *> function prototype specified in the REPOSITORY paragraph."
      *> A function-address-identifier is not among the places
      *> §2023:8.3.2.2 lets an externalized name be written in, so the
      *> content of identifier-1 is the function-prototype-name, and
      *> the address is that of the function the prototype names (GR2).
      *> kb/Work PB7800.
      *>
      *> FA78A is externalized "FX78A" and returns 7; FA78B is
      *> externalized "FX78B" and returns 1.
      *> WORD     content "PA78", the prototype of FX78A: the address
      *>          the prototype itself gives. A run unit that takes the
      *>          content for an externalized name finds none (NULL).
      *> CASE     the same word in lower-case letters is the same word.
      *> OTHER    content "FX78B", a prototype of FX78A whose word is
      *>          the externalized name of the other function: 7, not 1.
      *> NATIONAL the same name in a national item.
      *> VALUE    the same name as the value of a function-identifier.
      *> INNER    a contained program uses its container's REPOSITORY.
      *> PROGRAM  the program twin differs: §2023:8.3.2.2 maps
      *>          identifier-1 as "a program-name for which no AS
      *>          phrase is specified", so its content "QX78" is the
      *>          externalized name itself.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FA78A AS "FX78A".
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-RES PIC 9(4).
       PROCEDURE DIVISION RETURNING L-RES.
           MOVE 7 TO L-RES
           GOBACK.
       END FUNCTION FA78A.

       IDENTIFICATION DIVISION.
       FUNCTION-ID. FA78B AS "FX78B".
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-RES PIC 9(4).
       PROCEDURE DIVISION RETURNING L-RES.
           MOVE 1 TO L-RES
           GOBACK.
       END FUNCTION FA78B.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7800M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC
           FUNCTION PA78 AS "FX78A"
           FUNCTION FX78B AS "FX78A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FP USAGE FUNCTION-POINTER TO PA78.
       01  FQ USAGE FUNCTION-POINTER TO PA78.
       01  PP USAGE PROGRAM-POINTER.
       01  WN PIC X(8) VALUE "PA78".
       01  WG PIC N(8) VALUE N"FX78B".
       01  WL PIC X(8) VALUE "pa78".
       01  WQ PIC X(8) VALUE "QX78".
       01  R PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET FQ TO ADDRESS OF FUNCTION PA78
           SET FP TO ADDRESS OF FUNCTION WN
           IF FP = FQ DISPLAY "WORD SAME"
           ELSE DISPLAY "WORD OTHER" END-IF
           SET FP TO NULL
           SET FP TO ADDRESS OF FUNCTION WL
           IF FP = FQ DISPLAY "CASE SAME"
           ELSE DISPLAY "CASE OTHER" END-IF
           MOVE "FX78B" TO WN
           SET FP TO ADDRESS OF FUNCTION WN
           MOVE FUNCTION FP () TO R
           IF R = 7 DISPLAY "OTHER SEVEN"
           ELSE DISPLAY "OTHER ANOTHER" END-IF
           SET FP TO NULL
           SET FP TO ADDRESS OF FUNCTION WG
           IF FP = FQ DISPLAY "NATIONAL SAME"
           ELSE DISPLAY "NATIONAL OTHER" END-IF
           MOVE "fx78b" TO WN
           SET FP TO NULL
           SET FP TO ADDRESS OF FUNCTION FUNCTION UPPER-CASE (WN)
           IF FP = FQ DISPLAY "VALUE SAME"
           ELSE DISPLAY "VALUE OTHER" END-IF
           CALL "PB7800I"
           SET PP TO ADDRESS OF PROGRAM WQ
           CALL PP
           STOP RUN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7800I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FI USAGE FUNCTION-POINTER TO PA78.
       01  FJ USAGE FUNCTION-POINTER TO PA78.
       01  WI PIC X(8) VALUE "PA78".
       PROCEDURE DIVISION.
           SET FJ TO ADDRESS OF FUNCTION PA78
           SET FI TO ADDRESS OF FUNCTION WI
           IF FI = FJ DISPLAY "INNER SAME"
           ELSE DISPLAY "INNER OTHER" END-IF
           GOBACK.
       END PROGRAM PB7800I.
       END PROGRAM PB7800M.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PQ78 AS "QX78".
       PROCEDURE DIVISION.
           DISPLAY "PROGRAM QX78"
           GOBACK.
       END PROGRAM PQ78.
