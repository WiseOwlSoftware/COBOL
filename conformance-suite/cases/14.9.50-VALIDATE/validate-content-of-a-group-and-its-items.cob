      *>--- conformance-case
      *> id: validate-content-of-a-group-and-its-items
      *> rules: [GR-14.9.50.4-4, GR-14.9.50.4-6, GR-14.9.50.4-7,
      *>    GR-8.4.3.2.4-1, GR-13.18.18.4-1]
      *> accept: {from: 2023}
      *> requires: [A.3-46, A.4.14]
      *> source-format: fixed
      *>---
      *> The content validation stage of VALIDATE where a group and items
      *> below it are both subject to it (§2023:14.9.50.4 GR6 c). A
      *> content-validation entry of a group bars one below it
      *> (§2023:13.18.63.3 SR36, SR13), so the items below G have a CLASS
      *> clause and G has the level-88 entry; below the group T, which has
      *> no entry, each X has one.
      *> 1  G holds "AB12": A, B are alphabetic and G has an allowed value.
      *> 2  "1B12": A is not alphabetic, though G's entry allows the value.
      *> 3  "BB12": A and B are alphabetic, and G's value is not allowed.
      *> 4  each occurrence of X is "processed independently of the other
      *>    occurrences" (GR7 b): its entry is applied twice (CHECK X),
      *>    both values are allowed, and nothing is raised.
      *> 5  the second X alone has a value that is not allowed.
      *> 6  S, which stands after Q, moves "Y" to RCV by its DESTINATION
      *>    clause at stage two, "executed for all the elements of the
      *>    operand before each next stage" (GR4), and
      *>    the function of Q's WHEN phrase is activated when the condition
      *>    is evaluated, at stage three (§2023:8.4.3.2.4 GR1: the value
      *>    "is determined when the function is referenced at runtime"):
      *>    ISYC(RCV) is 1, the entry applies, and "Z" is not in its set.
      *>    An activation ahead of stage two, or a check of Q before S is
      *>    distributed, would read "N", and nothing would be raised.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. TRACEC.
       DATA DIVISION.
       LINKAGE SECTION.
       01  TAG           PIC X.
       01  RES           PIC 9.
       PROCEDURE DIVISION USING TAG RETURNING RES.
           DISPLAY "  CHECK " TAG
           MOVE 1 TO RES
           GOBACK.
       END FUNCTION TRACEC.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. ISYC.
       DATA DIVISION.
       LINKAGE SECTION.
       01  ARG           PIC X.
       01  RES           PIC 9.
       PROCEDURE DIVISION USING ARG RETURNING RES.
           IF ARG = "Y"
               MOVE 1 TO RES
           ELSE
               MOVE 0 TO RES
           END-IF
           GOBACK.
       END FUNCTION ISYC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALCGI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION TRACEC
           FUNCTION ISYC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  RCV           PIC X VALUE "N".
       01  G.
           88  VALUES "AB12" "1B12" ARE VALID.
           05  H.
               10  A     PIC X CLASS IS ALPHABETIC.
               10  B     PIC X CLASS IS ALPHABETIC.
           05  C         PIC X(2).
       01  TT.
           05  T         OCCURS 2.
               10  X     PIC X.
                   88  VALUE "X" VALID WHEN FUNCTION TRACEC("X") = 1.
               10  Y     PIC X.
       01  G2.
           05  Q         PIC X VALUE "Z".
               88  VALUE "Q" VALID WHEN FUNCTION ISYC(RCV) = 1.
           05  S         PIC X VALUE "Y" DESTINATION IS RCV.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-CONTENT SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-CONTENT.
       D-C.
           DISPLAY "  EC-VALIDATE-CONTENT".
       END DECLARATIVES.
       MAIN SECTION.
       M-PARA.
           >>TURN EC-VALIDATE CHECKING ON
           DISPLAY "1 group and items allowed"
           MOVE "AB12" TO G
           VALIDATE G
           DISPLAY "2 an item of the group"
           MOVE "1B12" TO G
           VALIDATE G
           DISPLAY "3 the group alone"
           MOVE "BB12" TO G
           VALIDATE G
           DISPLAY "4 each occurrence"
           MOVE "XYXY" TO TT
           VALIDATE TT
           DISPLAY "5 the second occurrence"
           MOVE "XYZY" TO TT
           VALIDATE TT
           DISPLAY "6 after stage two"
           VALIDATE G2
           DISPLAY "RCV " RCV
           STOP RUN.
       END PROGRAM VALCGI.
