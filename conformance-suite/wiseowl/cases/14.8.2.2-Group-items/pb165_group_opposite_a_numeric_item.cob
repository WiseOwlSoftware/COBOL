      *>--- conformance-case
      *> id: pb165_group_opposite_a_numeric_item
      *> rules: [SR-14.8.2.2-1, 2014-SR-14.8.1.1-1]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB165. WiseOwl COBOL's own reading of §2023:14.8.2.2
      *> SR1 (docs/conformance/3/D-GROUP-ELEMENTARY-MATCH.md). The
      *> condition is that one of the two items is an alphanumeric
      *> group, and the rule asks that "that argument or the formal
      *> parameter corresponding to that argument shall be an
      *> alphanumeric group item or an elementary item of category
      *> alphanumeric", which one of the two always is. We require it
      *> of both: the item opposite the group is an alphanumeric group
      *> or an elementary item of category alphanumeric. So a numeric
      *> item of the length of the group does not conform by reference
      *> (case 1, in either direction case 3), an alphanumeric one does
      *> (case 2).
       >>TURN EC-PROGRAM-ARG-MISMATCH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB165GON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A8 PIC X(8) VALUE "ABCDEFGH".
       01 N8 PIC 9(8) VALUE 12345678.
       01 G8.
          05 G8A PIC X(4) VALUE "WXYZ".
          05 G8B PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "PB165GOG" USING BY REFERENCE N8
               ON EXCEPTION DISPLAY "1 N8->G8 REF EXC"
               NOT ON EXCEPTION DISPLAY "1 N8->G8 REF OK"
           END-CALL
           CALL "PB165GOG" USING BY REFERENCE A8
               ON EXCEPTION DISPLAY "2 X8->G8 REF EXC"
               NOT ON EXCEPTION DISPLAY "2 X8->G8 REF OK"
           END-CALL
           CALL "PB165GO9" USING BY REFERENCE G8
               ON EXCEPTION DISPLAY "3 G8->N8 REF EXC"
               NOT ON EXCEPTION DISPLAY "3 G8->N8 REF OK"
           END-CALL
           STOP RUN.
       END PROGRAM PB165GON.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB165GOG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L.
          05 LA PIC X(4).
          05 LB PIC X(4).
       PROCEDURE DIVISION USING L.
       P1.
           GOBACK.
       END PROGRAM PB165GOG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB165GO9.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(8).
       PROCEDURE DIVISION USING L.
       P1.
           GOBACK.
       END PROGRAM PB165GO9.
