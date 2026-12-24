      *>--- conformance-case
      *> id: pb7235-group-class-non-character-subordinate
      *> rules: [GR-13.18.11.4-2, GR-13.18.11.4-3, GR-13.18.11.4-4]
      *> accept: {from: 2002}
      *> requires: [A.3-15, A.3-46, A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.11.4 GR4 applies GR2 and GR3 to each subordinate
      *> elementary item of the group; GR3 checks "each character of the
      *> value of the data item as described in 8.8.4.4". An item whose
      *> usage is neither display nor national holds no characters. The
      *> class condition admits such an item only for NUMERIC over a
      *> numeric item (§2023:8.8.4.4.3 SR3, SR8), whose test reads the
      *> item itself (§2023:8.8.4.4.4 GR3 n) 1. b. and c.); every other
      *> class leaves it unchecked (docs/conformance/3,
      *> D-VALIDATE-CLASS-NON-CHARACTER).
      *>   G1 CLASS ALPHABETIC over G1-X PIC X, G1-B PIC 9(4) BINARY
      *>   G2 CLASS NUMERIC over G2-B PIC 99 BINARY, G2-D PIC 9
      *> Expected, case by case:
      *>  1 G1-X "A", G1-B 1234: G1-B is not checked: nothing raised.
      *>  2 G1-X "1": not a letter or space (GR3 b): CONTENT.
      *>  3 G2-B 42, G2-D "7": both numeric: nothing raised.
      *>  4 G2-B's byte is X"C8", 200 in a one-byte binary item, outside
      *>    PIC 99: stage one checks the item for compatibility with its
      *>    PICTURE (§2023:14.9.50.4 GR6 a): FORMAT, and so no content
      *>    check (GR2). Stage one is the NUMERIC class test itself, so
      *>    the group's NUMERIC test holds for every item that reaches it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7235GN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  G1        CLASS IS ALPHABETIC.
               10  G1-X  PIC X.
               10  G1-B  PIC 9(4) BINARY.
           05  G2        CLASS IS NUMERIC.
               10  G2-B  PIC 99 BINARY.
               10  G2-D  PIC 9.
           05  G2W       REDEFINES G2 PIC X(2).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-FORMAT SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-FORMAT.
       D-F.
           DISPLAY "  EC-VALIDATE-FORMAT".
       D-CONTENT SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-CONTENT.
       D-C.
           DISPLAY "  EC-VALIDATE-CONTENT".
       END DECLARATIVES.
       MAIN SECTION.
       M-PARA.
           >>TURN EC-VALIDATE CHECKING ON
           DISPLAY "1 G1-B binary"
           MOVE "A" TO G1-X
           MOVE 1234 TO G1-B
           VALIDATE G1
           DISPLAY "2 G1-X digit"
           MOVE "1" TO G1-X
           VALIDATE G1
           DISPLAY "3 G2 valid"
           MOVE 42 TO G2-B
           MOVE 7 TO G2-D
           VALIDATE G2
           DISPLAY "4 G2-B out of range"
           MOVE X"C8" TO G2W (1:1)
           VALIDATE G2
           DISPLAY "done"
           STOP RUN.
