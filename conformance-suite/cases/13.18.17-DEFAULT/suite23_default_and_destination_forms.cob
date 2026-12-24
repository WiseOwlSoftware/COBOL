      *>--- conformance-case
      *> id: suite23_default_and_destination_forms
      *> rules: [FMT-13.18.17.2, SR-13.18.17.3-1, FMT-13.18.18.2]
      *> accept: {from: 2023}
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.17.2: DEFAULT IS and a literal, an identifier or
      *> NONE; IS may be left out. §2023:13.18.18.2: DESTINATION IS
      *> and one identifier or more. Every subject has a class that
      *> §2023:13.18.17.3 SR1 does not name: alphanumeric, numeric,
      *> alphabetic, boolean and national.
      *> In the first VALIDATE each item holds spaces, so its default
      *> value is established (§2023:13.18.17.4 GR1a) and moved to
      *> its destinations (§2023:13.18.18.4 GR3): the literal for A,
      *> E and F, the content of W-SRC for B; D has DEFAULT NONE, so
      *> its destination is unchanged (GR4). In the second each item
      *> holds its own content and that is moved (GR2).
      *> Fails if a form is refused, if only the first DESTINATION
      *> operand receives, if the identifier's or the literal's value
      *> is not the default, or if NONE gives one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23DFLT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-SRC PIC 9(3) VALUE 42.
       01  R.
           05  A PIC X(3) DEFAULT IS "lit" DESTINATION IS A1 A2 A3.
           05  B PIC 9(3) DEFAULT W-SRC DESTINATION B1.
           05  D PIC A(3) DEFAULT IS NONE DESTINATION IS D1.
           05  E PIC 1(3) DEFAULT B"101" DESTINATION IS E1.
           05  F PIC N(3) DEFAULT IS N"nat" DESTINATION IS F1.
       01  T.
           05  A1 PIC X(3).
           05  A2 PIC X(3).
           05  A3 PIC X(3).
           05  B1 PIC 9(3).
           05  D1 PIC X(3).
       01  E1 PIC 1(3).
       01  F1 PIC N(3).
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM CLEAR-P.
           MOVE SPACES TO R.
           MOVE SPACES TO F.
           VALIDATE R.
           DISPLAY "SPACES  " T.
           IF E1 = B"101"
               DISPLAY "BOOLEAN DEFAULT"
           ELSE
               DISPLAY "BOOLEAN WRONG"
           END-IF.
           IF F1 = N"nat"
               DISPLAY "NATIONAL DEFAULT"
           ELSE
               DISPLAY "NATIONAL WRONG"
           END-IF.
           PERFORM CLEAR-P.
           MOVE "own" TO A.
           MOVE 7 TO B.
           MOVE "abc" TO D.
           MOVE B"011" TO E.
           MOVE N"xyz" TO F.
           VALIDATE R.
           DISPLAY "CONTENT " T.
           IF E1 = B"011"
               DISPLAY "BOOLEAN CONTENT"
           ELSE
               DISPLAY "BOOLEAN WRONG"
           END-IF.
           IF F1 = N"xyz"
               DISPLAY "NATIONAL CONTENT"
           ELSE
               DISPLAY "NATIONAL WRONG"
           END-IF.
           STOP RUN.
       CLEAR-P.
           MOVE "---" TO A1 A2 A3 D1.
           MOVE 999 TO B1.
           MOVE B"111" TO E1.
           MOVE N"---" TO F1.
