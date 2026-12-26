      *>--- conformance-case
      *> id: validate-content-of-an-item-before-its-group
      *> rules: [GR-14.9.50.4-6, 2014-GR-14.9.46.3-6,
      *>    2002-GR-14.8.46.3-6]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:14.9.50.4 GR6 c): "If both a group item and a
      *> subordinate data item are subject to content validation,
      *> content validation on the subordinate data item is applied
      *> before content validation on the group item." (§2002:14.8.46.3
      *> GR6c and §2014:14.9.46.3 GR6c say the same.) One of the two has
      *> a CLASS clause and the other a level-88 entry, for at 2023 an
      *> entry of the group bars one below it (§2023:13.18.63.3 SR36,
      *> SR13).
      *> The WHEN condition of the entry activates SETC, which stores
      *> NC in the external record: the character that the CLASS clause
      *> checks is another one after the check of the entry than before
      *> it. The entry allows its item's value in every run, so the
      *> CLASS clause alone decides.
      *> G has the entry, and A below it the CLASS clause, so A is
      *> checked before SETC is activated:
      *> 1  A is "A", and SETC makes it "1" later: A is valid.
      *> H has the CLASS clause, and P below it the entry, so H is
      *> checked after SETC is activated:
      *> 2  Q is "1", and SETC has made it "Q": H is valid.
      *> 3  Q is "Q", and SETC has made it "1": H is invalid.
      *> A compiler that checks a group before its items has the
      *> opposite result in each run; one that applies every CLASS
      *> clause first has it in 2 and 3, and one that applies every
      *> level-88 entry first in 1.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. SETC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  VALORD-REC    EXTERNAL.
           05  A         PIC X.
           05  B         PIC X.
           05  P         PIC X.
           05  Q         PIC X.
       LINKAGE SECTION.
       01  TARGET-ITEM   PIC X.
       01  NEW-CHAR      PIC X.
       01  RES           PIC 9.
       PROCEDURE DIVISION USING TARGET-ITEM NEW-CHAR RETURNING RES.
           IF TARGET-ITEM = "A"
               MOVE NEW-CHAR TO A
           ELSE
               MOVE NEW-CHAR TO Q
           END-IF
           MOVE 1 TO RES
           GOBACK.
       END FUNCTION SETC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALORD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION SETC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NC            PIC X.
       01  VALORD-REC    EXTERNAL.
           05  G.
               88  VALUES "AZ" "1Z" ARE VALID
                       WHEN FUNCTION SETC("A" NC) = 1.
               10  A     PIC X CLASS IS ALPHABETIC.
               10  B     PIC X.
           05  H         CLASS IS ALPHABETIC.
               10  P     PIC X.
                   88  VALUE "P" IS VALID
                       WHEN FUNCTION SETC("Q" NC) = 1.
               10  Q     PIC X.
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
           DISPLAY "1 item CLASS, valid when checked"
           MOVE "AZ" TO G
           MOVE "1" TO NC
           VALIDATE G
           DISPLAY "  " G
           DISPLAY "2 group CLASS, valid when checked"
           MOVE "P1" TO H
           MOVE "Q" TO NC
           VALIDATE H
           DISPLAY "  " H
           DISPLAY "3 group CLASS, invalid when checked"
           MOVE "PQ" TO H
           MOVE "1" TO NC
           VALIDATE H
           DISPLAY "  " H
           STOP RUN.
       END PROGRAM VALORD.
