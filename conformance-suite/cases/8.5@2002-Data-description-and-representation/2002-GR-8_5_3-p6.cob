      *>--- conformance-case
      *> id: 2002-GR-8_5_3-p6
      *> rules: [2002-GR-8.5.3-p6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.3 p6 (Data description and representation). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: 14.8.4.2 SR11: a Format 1 CALL shall not pass a
      *> strongly-typed group item by reference; the program-prototype
      *> CALL admits it (14.7.1), with equivalent type declarations
      *> across elements; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
      *> Corrected by hand: a program prototype's data division may
      *> contain only a linkage section (§2002:10.5.2 SR5e), so the
      *> prototype declares its type there (TYPEDEF is restricted only
      *> to level 1, §2002:13.14.2 SR14), equivalent to the
      *> declarations of the other source units (§2002:8.5.3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  PT-TYPE TYPEDEF STRONG.
           05  PT-X  PIC 9(3).
           05  PT-Y  PIC X(4).
       01  LK-PT TYPE PT-TYPE.
       PROCEDURE DIVISION USING LK-PT.
       END PROGRAM SUBPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM SUBPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PT-TYPE TYPEDEF STRONG.
           05  PT-X  PIC 9(3).
           05  PT-Y  PIC X(4).
       01  MY-PT TYPE PT-TYPE.
       01  ED-X  PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE 123 TO PT-X OF MY-PT
           MOVE "ABCD" TO PT-Y OF MY-PT
           CALL "SUBPROG" AS SUBPROG USING MY-PT
           MOVE PT-X OF MY-PT TO ED-X
           DISPLAY ED-X
           DISPLAY PT-Y OF MY-PT
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PT-TYPE TYPEDEF STRONG.
           05  PT-X  PIC 9(3).
           05  PT-Y  PIC X(4).
       01  ED-X  PIC ZZ9.
       LINKAGE SECTION.
       01  LK-PT TYPE PT-TYPE.
       PROCEDURE DIVISION USING LK-PT.
           MOVE PT-X OF LK-PT TO ED-X
           DISPLAY ED-X
           DISPLAY PT-Y OF LK-PT
           MOVE 456 TO PT-X OF LK-PT
           MOVE "WXYZ" TO PT-Y OF LK-PT
           GOBACK.
       END PROGRAM SUBPROG.
