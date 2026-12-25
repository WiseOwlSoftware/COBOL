      *>--- conformance-case
      *> id: suite23_value_every_format
      *> rules: [FMT-13.18.63.2, 2014-FMT-13.18.63.1,
      *>    2002-FMT-13.16.61.1, 2002-SR-13.16.61.2-7,
      *>    2014-SR-13.18.63.2-7, SR-13.18.63.3-17,
      *>    2014-GR-8.3.1.1.1-p2]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11, A.4.14]
      *> source-format: fixed
      *>---
      *> V3: format 5 with THROUGH, where 3 is allowed and 4 is not.
      *> §2023:13.18.63.2, each format with its words written and left
      *> out. 1: VALUE IS, VALUE. 2: VALUES ARE, two FROM phrases, one
      *> with TO; VALUE IS. 3: VALUES ARE with a literal and a THRU
      *> range, IN alphabet-name-1, WHEN SET TO FALSE IS; VALUE with
      *> THROUGH, no IN, FALSE alone. 4: VALUES ARE with three
      *> literals, VALUE IS, VALUE. 5: VALUES with a literal and a
      *> range, ARE VALID; VALUE, IS INVALID, WHEN; the range IN an
      *> alphabet is
      *> in suite23_content_validation_range_in_alphabet.
      *> T1 is a b, then x x (§2023:13.18.63.4 GR12, GR13).
      *> REV orders C B A before the rest: "B" is in the range C to A.
      *> V1: 2 is allowed, 6 is not. V2: 7 is forbidden only while
      *> W-ON is Y.
      *> Fails if a form is refused or its literals are not used.
      *> §2014:8.3.1.1.1 p2 lists the types of user-defined words. REV
      *> is an alphabet-name, C1-ON a condition-name, R a report-name
      *> and SYM-LF a symbolic-character: the program declares each.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23VFMT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV IS "C" "B" "A" "D"
           SYMBOLIC CHARACTERS SYM-LF SYM-FF SYM-CR
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "S23VFMT.TXT".
           SELECT CHK ASSIGN TO "S23VFMT.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  A1 PIC X(3) VALUE IS "one".
       01  A2 PIC X(3) VALUE "two".
       01  T1-G.
           05  T1 PIC X OCCURS 4 TIMES
               VALUES ARE "a" "b" FROM (1) "x" FROM (3) TO (4).
       01  T2-G.
           05  T2 PIC X OCCURS 2 TIMES VALUE IS "c" FROM (1).
       01  C1 PIC X VALUE "B".
           88  C1-ON VALUES ARE "Q" "C" THRU "A" IN REV
               WHEN SET TO FALSE IS "n".
       01  C2 PIC 9 VALUE 5.
           88  C2-ON VALUE 4 THROUGH 6 FALSE 0.
       01  C3 PIC X VALUE "Z".
           88  C3-ON VALUE "Z" WHEN SET TO FALSE IS "n".
       01  W-ON PIC X VALUE "Y".
       01  VR.
           05  V1 PIC 9.
               88  VALUES 1 THRU 3 5 ARE VALID.
           05  V2 PIC 9.
               88  VALUE 7 IS INVALID WHEN W-ON = "Y".
               05  V3 PIC 9.
                   88  VALUES 1 THROUGH 3 ARE VALID.
       01  ST.
           05  S1 PIC X
               VALIDATE-STATUS "E" WHEN ERROR ON CONTENT FOR V1
               VALIDATE-STATUS "-" WHEN NO ERROR ON CONTENT FOR V1.
           05  S2 PIC X
               VALIDATE-STATUS "E" WHEN ERROR ON CONTENT FOR V2
               VALIDATE-STATUS "-" WHEN NO ERROR ON CONTENT FOR V2.
           05  S3 PIC X
               VALIDATE-STATUS "E" WHEN ERROR ON CONTENT FOR V3
               VALIDATE-STATUS "-" WHEN NO ERROR ON CONTENT FOR V3.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(12) VALUE SPACES.
       REPORT SECTION.
       RD  R.
       01  D TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC X OCCURS 3 TIMES STEP 2
               VALUES ARE "p" "q" "r".
           03  COLUMN 7 PIC X VALUE IS "t".
           03  COLUMN 8 PIC X VALUE "s".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "1 " A1 " " A2.
           DISPLAY "2 " T1-G " " T2-G.
           IF C1-ON DISPLAY "3 IN THE RANGE OF REV"
           ELSE DISPLAY "3 NOT IN THE RANGE OF REV" END-IF.
           IF C2-ON DISPLAY "3 IN 4 TO 6"
           ELSE DISPLAY "3 NOT IN 4 TO 6" END-IF.
           SET C3-ON TO FALSE.
           SET C2-ON TO FALSE.
           IF C2 = 0 DISPLAY "3 FALSE " C3 " ZERO"
           ELSE DISPLAY "3 FALSE " C3 " NOT ZERO" END-IF.
           OPEN OUTPUT PRT.
           INITIATE R.
           GENERATE D.
           TERMINATE R.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           DISPLAY "4 " WS-LINE (1:8).
           MOVE 2 TO V1. MOVE 7 TO V2. MOVE 3 TO V3.
           VALIDATE VR.
           DISPLAY "5 " ST.
           MOVE 6 TO V1.
           MOVE 4 TO V3.
           MOVE "N" TO W-ON.
           VALIDATE VR.
           DISPLAY "5 " ST.
           STOP RUN.
       TAKE-BYTE.
           IF CHK-REC NOT = SYM-LF AND NOT = SYM-FF AND NOT = SYM-CR
               ADD 1 TO WS-I
               IF WS-I NOT > 12
                   MOVE CHK-REC TO WS-LINE (WS-I:1)
               END-IF
           END-IF.
