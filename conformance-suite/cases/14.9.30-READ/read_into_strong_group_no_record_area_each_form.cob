      *>--- conformance-case
      *> id: read_into_strong_group_no_record_area_each_form
      *> rules: [2002-SR-14.8.29.2-3, 2014-SR-14.9.29.2-2,
      *>    SR-14.9.30.3-2, 2002-GR-14.8.29.3-5, 2014-GR-14.9.29.3-6,
      *>    GR-14.9.30.4-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.30.3 SR2 (§2002:14.8.29.2 SR3, §2014:14.9.29.2
      *> SR2) stands under ALL FORMATS: "there shall be at most one
      *> record area subordinate to the FD for file-name-1". S, V and
      *> L have no record area, so each READ into a strongly-typed
      *> group is accepted, and the record moves as "an alphanumeric
      *> group item of the maximum size established by the RECORD
      *> clause" (GR6; 2002: GR5), without conversion: a sequential
      *> READ and a READ NEXT into an element of a table, a READ of a
      *> file with the RECORD VARYING clause, a random READ and a
      *> READ NEXT of a relative file. The group is an ordinary
      *> receiving item afterwards: 123 + 1 = 124. The second record
      *> of S has two characters and the rest of the group is spaces.
      *> A READ at the end leaves the group as it was (GR5; 2002:
      *> GR4). Fails if one form of READ is refused or moves nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSNEF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "RSNEFS.DAT".
           SELECT S ASSIGN TO "RSNEFS.DAT".
           SELECT V ASSIGN TO "RSNEFS.DAT".
           SELECT LW ASSIGN TO "RSNEFL.DAT"
               ORGANIZATION IS RELATIVE.
           SELECT L ASSIGN TO "RSNEFL.DAT"
               ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD  SW RECORD CONTAINS 2 TO 7 CHARACTERS.
       01  SW2 PIC X(2).
       01  SW7 PIC X(7).
       FD  S RECORD CONTAINS 2 TO 7 CHARACTERS.
       FD  V RECORD IS VARYING IN SIZE FROM 2 TO 7 CHARACTERS
               DEPENDING ON VN.
       FD  LW RECORD CONTAINS 7 CHARACTERS.
       01  LW7 PIC X(7).
       FD  L RECORD CONTAINS 7 CHARACTERS.
       WORKING-STORAGE SECTION.
       01  T1 IS TYPEDEF STRONG.
           05 A1 PIC X(3).
           05 A2 PIC 9(3).
           05 A3 PIC X.
       01  T2 IS TYPEDEF STRONG.
           05 E TYPE T1 OCCURS 2 TIMES.
       01  W TYPE T1.
       01  TBL TYPE T2.
       01  RK PIC 9 VALUE 1.
       01  VN PIC 9 VALUE 0.
       01  I PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT SW LW.
           MOVE "ABC123F" TO SW7.
           WRITE SW7.
           MOVE "XY" TO SW2.
           WRITE SW2.
           MOVE "GHI456J" TO LW7.
           WRITE LW7.
           MOVE "KLM789N" TO LW7.
           WRITE LW7.
           CLOSE SW LW.
           OPEN INPUT S V L.
           READ S INTO W AT END DISPLAY "NONE" END-READ.
           DISPLAY "READ " A1 OF W " " A3 OF W.
           ADD 1 TO A2 OF W.
           IF A2 OF W = 124 DISPLAY "ADD 124" END-IF.
           READ S NEXT INTO E OF TBL (I)
               AT END DISPLAY "NONE" END-READ.
           DISPLAY "ELEMENT (" A1 OF TBL (2) ")(" A3 OF TBL (2) ")".
           READ V INTO W AT END DISPLAY "NONE" END-READ.
           DISPLAY "VARYING " A1 OF W " " A3 OF W.
           IF VN = 7 AND A2 OF W = 123 DISPLAY "SIZE 7" END-IF.
           MOVE 2 TO RK.
           READ L INTO W INVALID KEY DISPLAY "NONE" END-READ.
           DISPLAY "RANDOM " A1 OF W " " A3 OF W.
           READ L NEXT INTO W AT END DISPLAY "END " A1 OF W END-READ.
           CLOSE L.
           OPEN INPUT L.
           READ L NEXT INTO W AT END DISPLAY "NONE" END-READ.
           DISPLAY "NEXT " A1 OF W " " A3 OF W.
           CLOSE S V L.
           STOP RUN.
