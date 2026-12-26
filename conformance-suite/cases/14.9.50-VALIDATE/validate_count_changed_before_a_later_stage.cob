      *>--- conformance-case
      *> id: validate_count_changed_before_a_later_stage
      *> rules: [GR-14.9.50.4-7, GR-14.9.50.4-4, 2014-GR-14.9.46.3-7,
      *>    2014-GR-14.9.46.3-4, 2002-GR-14.8.46.3-7,
      *>    2002-GR-14.8.46.3-4]
      *> accept: {from: 2002}
      *> requires: [A.4.14, A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:14.9.50.4 GR7 c: the value of the DEPENDING item "is
      *> evaluated as soon as the clause is encountered during the
      *> format validation stage", and it "establishes, for this and all
      *> subsequent stages of processing of the current VALIDATE
      *> statement, the number of occurrences".
      *> GR4: "Each stage is executed for all the elements of the
      *> operand before each next stage", in the order format
      *> validation, input distribution, content validation, relation
      *> validation.
      *> In each record the count is 3 when the statement begins, and
      *> the DESTINATION clause of the item W stores 5 in it at stage
      *> two. Stages three and four still read a group of 3 characters:
      *>  1 the INVALID clause sees "XYZ": EC-VALIDATE-RELATION;
      *>  2 it does not see "XYZQR": no condition;
      *>  3 the 3 characters are spaces, so the group has its default
      *>    value, of its 3 characters, "ABC": EC-VALIDATE-RELATION;
      *>  4 the level 88 entry sees "XYZ": EC-VALIDATE-CONTENT.
      *> A clause that reads the item itself sees 5 characters, and the
      *> condition of each record is the other one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VCOUNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N1         PIC 9.
       01  R1.
           05  W1     PIC 9 DESTINATION N1.
           05  V1     INVALID WHEN V1 = "XYZ".
               10  V1-E PIC X OCCURS 1 TO 6 DEPENDING ON N1.
       01  N2         PIC 9.
       01  R2.
           05  W2     PIC 9 DESTINATION N2.
           05  V2     INVALID WHEN V2 = "XYZQR".
               10  V2-E PIC X OCCURS 1 TO 6 DEPENDING ON N2.
       01  N3         PIC 9.
       01  R3.
           05  W3     PIC 9 DESTINATION N3
                      INVALID WHEN V3 = "ABC".
           05  V3     DEFAULT "ABCDEF".
               10  V3-E PIC X OCCURS 1 TO 6 DEPENDING ON N3.
       01  N4         PIC 9.
       01  R4.
           05  W4     PIC 9 DESTINATION N4.
           05  V4.
               88  VALUE "XYZ" IS INVALID.
               10  V4-E PIC X OCCURS 1 TO 6 DEPENDING ON N4.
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
       D-RELATION SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-RELATION.
       D-R.
           DISPLAY "  EC-VALIDATE-RELATION".
       END DECLARATIVES.
       MAIN SECTION.
       M-PARA.
           >>TURN EC-VALIDATE CHECKING ON
           MOVE 6 TO N1
           MOVE "5XYZQRS" TO R1
           MOVE 3 TO N1
           DISPLAY "1 THE THREE CHARACTERS"
           VALIDATE R1
           IF N1 NOT = 5 DISPLAY "  COUNT NOT DISTRIBUTED" END-IF
           MOVE 6 TO N2
           MOVE "5XYZQRS" TO R2
           MOVE 3 TO N2
           DISPLAY "2 THE FIVE CHARACTERS"
           VALIDATE R2
           IF N2 NOT = 5 DISPLAY "  COUNT NOT DISTRIBUTED" END-IF
           MOVE 6 TO N3
           MOVE "5   QRS" TO R3
           MOVE 3 TO N3
           DISPLAY "3 THE DEFAULT VALUE"
           VALIDATE R3
           IF N3 NOT = 5 DISPLAY "  COUNT NOT DISTRIBUTED" END-IF
           MOVE 6 TO N4
           MOVE "5XYZQRS" TO R4
           MOVE 3 TO N4
           DISPLAY "4 THE LEVEL 88 ENTRY"
           VALIDATE R4
           IF N4 NOT = 5 DISPLAY "  COUNT NOT DISTRIBUTED" END-IF
           STOP RUN.
