      *>--- conformance-case
      *> id: pb7248-validate-odo-group-current-length
      *> rules: [GR-14.9.50.4-7, GR-13.18.38.4-8, GR-13.18.17.4-1,
      *>    2014-GR-14.9.46.3-7]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.38.4 GR8 a: when a group holding an occurs-
      *> depending table is referenced and data-name-1 is outside the
      *> group, "only that part of the table area that is specified by
      *> the value of the data item referenced by data-name-1" is used.
      *> §2023:14.9.50.4 GR7 c: data-name-1 "is evaluated as soon as the
      *> clause is encountered during the format validation stage" and
      *> the value "establishes, for this and all subsequent stages of
      *> processing of the current VALIDATE statement, the number of
      *> occurrences". §2023:13.18.17.4 GR1 b: a group's default value is
      *> established when its subordinate items contain all spaces, and
      *> then any subsequent reference to it uses the default value.
      *> Expected, case by case:
      *>  1 N1 = 3, V1 holds "XYZ" (and "QRS" beyond its length): V1's
      *>    DESTINATION moves its 3 characters: OUT1 "XYZ   ".
      *>  2 N1 = 3, V1's 3 characters are spaces ("QRS" beyond them):
      *>    the default is established; V1's default value is "ABCDEF"
      *>    at V1's length, "ABC": OUT1 "ABC   ".
      *>  3 N3 = 2; W3's DESTINATION moves 5 into N3 at stage two,
      *>    before V3's: V3 keeps the 2 occurrences stage one held:
      *>    OUT3 "XY    ", and N3 is 5 after the statement.
      *>  4 N4 = 3, V4 all spaces: W4's condition reads V4's default,
      *>    "ABC", which equals "ABC": EC-VALIDATE-RELATION.
      *>  5 V4 holds "XYZ": the condition reads the content, false.
      *>  6 N5 "3", an element of the operand before the table: OUT5
      *>    "XYZ   ".
      *>  7 N5 "*" is invalid on format (EC-VALIDATE-FORMAT), so its
      *>    default 2 is established and the count reads it (GR1):
      *>    OUT5 "XY    ".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7248V.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N1         PIC 9.
       01  OUT1       PIC X(6).
       01  R1.
           05  V1     DEFAULT "ABCDEF" DESTINATION OUT1.
               10  V1-E PIC X OCCURS 1 TO 6 DEPENDING ON N1.
       01  N3         PIC 9.
       01  OUT3       PIC X(6).
       01  R3.
           05  W3     PIC 9 DESTINATION N3.
           05  V3     DESTINATION OUT3.
               10  V3-E PIC X OCCURS 1 TO 6 DEPENDING ON N3.
       01  N4         PIC 9.
       01  R4.
           05  W4     PIC X INVALID WHEN V4 = "ABC".
           05  V4     DEFAULT "ABCDEF".
               10  V4-E PIC X OCCURS 1 TO 6 DEPENDING ON N4.
       01  OUT5       PIC X(6).
       01  R5.
           05  N5     PIC 9 DEFAULT 2.
           05  V5     DESTINATION OUT5.
               10  V5-E PIC X OCCURS 1 TO 6 DEPENDING ON N5.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-FORMAT SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-FORMAT.
       D-F.
           DISPLAY "  EC-VALIDATE-FORMAT".
       D-RELATION SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-RELATION.
       D-R.
           DISPLAY "  EC-VALIDATE-RELATION".
       END DECLARATIVES.
       MAIN SECTION.
       M-PARA.
           >>TURN EC-VALIDATE CHECKING ON
           MOVE 6 TO N1
           MOVE "XYZQRS" TO R1
           MOVE 3 TO N1
           VALIDATE R1
           DISPLAY "1 OUT1=[" OUT1 "]"
           MOVE 6 TO N1
           MOVE "   QRS" TO R1
           MOVE 3 TO N1
           VALIDATE R1
           DISPLAY "2 OUT1=[" OUT1 "]"
           MOVE 6 TO N3
           MOVE "5XYZQRS" TO R3
           MOVE 2 TO N3
           VALIDATE R3
           DISPLAY "3 OUT3=[" OUT3 "] N3=" N3
           MOVE 3 TO N4
           MOVE SPACES TO R4
           DISPLAY "4 V4 default"
           VALIDATE R4
           MOVE "AXYZ" TO R4
           DISPLAY "5 V4 content"
           VALIDATE R4
           MOVE "3XYZQRS" TO R5
           VALIDATE R5
           DISPLAY "6 OUT5=[" OUT5 "]"
           MOVE "*XYZQRS" TO R5
           DISPLAY "7 N5 invalid"
           VALIDATE R5
           DISPLAY "  OUT5=[" OUT5 "]"
           STOP RUN.
