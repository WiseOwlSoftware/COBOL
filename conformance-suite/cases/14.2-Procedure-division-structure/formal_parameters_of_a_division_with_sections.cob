      *>--- conformance-case
      *> id: formal_parameters_of_a_division_with_sections
      *> rules: [GR-14.2.3-4, GR-14.2.3-9, GR-14.2.3-10,
      *>    GR-14.2.3-11, 2014-GR-14.2.3-4, 2014-GR-14.2.3-9,
      *>    2014-GR-14.2.3-10, 2014-GR-14.2.3-11, 2002-GR-14.1.3-4,
      *>    2002-GR-14.1.3-9, 2002-GR-14.1.3-10, 2002-GR-14.1.3-11,
      *>    SR-14.2.2-2, GR-14.2.3-8, 2014-GR-14.2.3-8,
      *>    2002-GR-14.1.3-8, FMT-14.2.1]
      *> accept: {from: 2002}
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> §2023:14.2.3, FORMATS 1 AND 2 (§2014:14.2.3 and §2002:14.1.3
      *> likewise): the general rules of the formal parameters, here in
      *> programs whose header is followed by sections or by
      *> declaratives (format 1).
      *> TRANSITIVE: GR4, "Both the BY REFERENCE and the BY VALUE
      *> phrases are transitive across the parameters that follow
      *> them". A is a reference, B and C are values, D and E are
      *> references; the called program adds 1 to each: 12345 becomes
      *> 22356.
      *> CONTENT: GR9, the record of an argument passed by content
      *> "does not occupy the same storage area as the argument". The
      *> program shows ABC and stores ZZZ; the argument is still ABC.
      *> VALUE: GR10, the record "is a data item of the same
      *> description as the formal parameter", and the argument is its
      *> sender as in "a COMPUTE statement without the ROUNDED
      *> phrase": 12.7 of usage display gives 12 in PIC S9(4) BINARY.
      *> The program stores 99 there; the argument is still 12.7.
      *> DESCRIPTION: GR11, "references to data-name-1 and to
      *> data-name-2 are resolved in accordance with their description
      *> in the linkage section": the argument "1234" is two items of
      *> two digits, 12 and 34, and the returning item is a group whose
      *> characters are 34 and 12.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FPSECM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G VALUE "12345".
           05  A PIC 9.
           05  B PIC 9.
           05  C PIC 9.
           05  D PIC 9.
           05  E PIC 9.
       01  W PIC X(3) VALUE "ABC".
       01  V PIC 99V9 VALUE 12.7.
       01  V-E PIC Z9.9.
       01  X4 PIC X(4) VALUE "1234".
       01  R4 PIC X(4) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           CALL "FPSECA" AS NESTED USING A BY VALUE B C
               BY REFERENCE D E
           DISPLAY "TRANSITIVE " G
           CALL "FPSECC" AS NESTED USING BY CONTENT W
           DISPLAY "CALLER [" W "]"
           CALL "FPSECV" AS NESTED USING BY VALUE V
           MOVE V TO V-E
           DISPLAY "CALLER " V-E
           CALL "FPSECG" USING X4 RETURNING R4
           DISPLAY "RETURNED [" R4 "]"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FPSECA.
       DATA DIVISION.
       LINKAGE SECTION.
       01  A PIC 9.
       01  B PIC 9.
       01  C PIC 9.
       01  D PIC 9.
       01  E PIC 9.
       PROCEDURE DIVISION USING A BY VALUE B C BY REFERENCE D E.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       END DECLARATIVES.
       S1 SECTION.
       P1.
           ADD 1 TO A B C D E.
       S2 SECTION.
       P2.
           GOBACK.
       END PROGRAM FPSECA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FPSECC.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L PIC X(3).
       PROCEDURE DIVISION USING L.
       S1 SECTION.
       P1.
           DISPLAY "CONTENT [" L "]"
           MOVE "ZZZ" TO L.
       S2 SECTION.
       P2.
           GOBACK.
       END PROGRAM FPSECC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FPSECV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N-E PIC -(4)9.99.
       LINKAGE SECTION.
       01  N PIC S9(4) USAGE BINARY.
       PROCEDURE DIVISION USING BY VALUE N.
       S1 SECTION.
       P1.
           MOVE N TO N-E
           DISPLAY "VALUE " N-E
           MOVE 99 TO N.
       S2 SECTION.
       P2.
           GOBACK.
       END PROGRAM FPSECV.
       END PROGRAM FPSECM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FPSECG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F-E PIC Z9.
       01  S-E PIC Z9.
       LINKAGE SECTION.
       01  L.
           05  L1 PIC 99.
           05  L2 PIC 99.
       01  R.
           05  R1 PIC X(2).
           05  R2 PIC X(2).
       PROCEDURE DIVISION USING L RETURNING R.
       S1 SECTION.
       P1.
           MOVE L1 TO F-E
           MOVE L2 TO S-E
           DISPLAY "DESCRIPTION " F-E " " S-E.
       S2 SECTION.
       P2.
           MOVE L2 TO R1
           MOVE L1 TO R2
           GOBACK.
       END PROGRAM FPSECG.
