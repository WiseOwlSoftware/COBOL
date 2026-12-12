      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb3229-write-from-group-function
      *> rules: [SR-14.9.51.3-4]
      *> accept: [2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB3229 review R1-1. §2023:14.9.51.3 SR4: "If identifier-1 is a function-identifier, it shall
      *> reference an alphanumeric or national function." A user-defined function's temporary item has "the
      *> description, class, and category" of its RETURNING item (§2023:8.4.3.2.4 GR1), and "an alphanumeric
      *> group item has class and category alphanumeric" (§2023:8.5.2.1). So P3229GF, which returns the
      *> alphanumeric group G, is an alphanumeric function and WRITE R FROM FUNCTION P3229GF is legal; its
      *> value is G's ten characters, "ABCDE" then the display digits of 12345 (§2023:14.9.51.4 GR5: the
      *> FROM phrase moves identifier-1 to record-name-1, a group move, §2023:14.9.25.4 GR4).
      *> Expected: [ABCDE12345].
       IDENTIFICATION DIVISION.
       FUNCTION-ID. P3229GF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 G.
          05 G1 PIC X(5).
          05 G2 PIC 9(5).
       PROCEDURE DIVISION RETURNING G.
           MOVE "ABCDE" TO G1
           MOVE 12345 TO G2
           GOBACK.
       END FUNCTION P3229GF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3229GW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION P3229GF.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "p3229gw.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
           WRITE R FROM FUNCTION P3229GF
           CLOSE F
           OPEN INPUT F
           READ F
           DISPLAY "[" R "]"
           CLOSE F
           GOBACK.
       END PROGRAM P3229GW.
      *>--- test
      *> id: pb3229-write-from-strong-group-function
      *> rules: [SR-14.9.51.3-4]
      *> portable: unverified
      *>---
      *> kb/Work PB3229 review round 1, R1-1. §2023:14.9.51.3 SR4: "If identifier-1 is a
      *> function-identifier, it shall reference an alphanumeric or national function." A
      *> user-defined function's temporary item has the class and category of its RETURNING item
      *> (§2023:8.4.3.2.4 GR1), and "Both the class and the category of a strongly-typed group item
      *> are the type-name specified in the TYPE clause" (§2023:8.5.2.1). P3229SF returns G, of the
      *> strong type T, so its category is T: it is no alphanumeric or national function and the
      *> WRITE is refused, its message naming the category T. (The alphanumeric-group twin,
      *> pb3229-write-from-group-function, is accepted.)
       IDENTIFICATION DIVISION.
       FUNCTION-ID. P3229SF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF STRONG.
          05 T1 PIC X(5).
          05 T2 PIC 9(5).
       LINKAGE SECTION.
       01 G TYPE T.
       PROCEDURE DIVISION RETURNING G.
           MOVE "ABCDE" TO T1 OF G
           MOVE 12345 TO T2 OF G
           GOBACK.
       END FUNCTION P3229SF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3229SW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION P3229SF.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "p3229sw.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
           WRITE R FROM FUNCTION P3229SF
           CLOSE F
           STOP RUN.
       END PROGRAM P3229SW.
      *>--- test
      *> id: pb5579-write-file-no-from
      *> rules: [SR-14.9.51.3-7, 2002-SR-14.8.47.2-7]
      *> portable: unverified
      *>---
      *> kb/Work PB5579 - §2002:14.8.47.2 SR7 "If the FILE phrase is specified, the FROM phrase shall also be specified"
      *> (§2023:14.9.51.3 SR7). A WRITE FILE names no record, so without FROM it releases nothing. Expected: COBOL7351.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5579N03.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P5579N03.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(10).
       WORKING-STORAGE SECTION.
       01 W10 PIC X(10) VALUE "EXACT-TEN!".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           WRITE FILE F.
           CLOSE F.
           STOP RUN.
      *>--- test
      *> id: pb5579-write-file-numeric-literal
      *> rules: [SR-14.9.51.3-7, 2002-SR-14.8.47.2-7]
      *> portable: unverified
      *>---
      *> kb/Work PB5579 - §2002:14.8.47.2 SR7b "literal-1 shall be an alphanumeric, boolean, or national literal and shall
      *> not be a figurative constant": a numeric literal and the figurative constant SPACE are both refused. Expected: COBOL7352.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5579N05.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P5579N05.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(10).
       WORKING-STORAGE SECTION.
       01 W10 PIC X(10) VALUE "EXACT-TEN!".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           WRITE FILE F FROM 12.
           WRITE FILE F FROM SPACE.
           CLOSE F.
           STOP RUN.
      *>--- test
      *> id: pb5579-write-file-object-reference
      *> rules: [SR-14.9.51.3-8, 2002-SR-14.8.47.2-8]
      *> portable: unverified
      *>---
      *> kb/Work PB5579 - §2002:14.8.47.2 SR8 "the description of identifier-1, including its subordinate data items, shall
      *> not contain a data item described with a USAGE OBJECT REFERENCE clause". Expected: COBOL7352.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5579N11.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P5579N11.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(10).
       WORKING-STORAGE SECTION.
       01 W10 PIC X(10) VALUE "EXACT-TEN!".
       01 OBJ USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           WRITE FILE F FROM OBJ.
           CLOSE F.
           STOP RUN.
      *>--- test
      *> id: pb5579-write-file-bit-misaligned
      *> rules: [SR-14.9.51.3-9, 2002-SR-14.8.47.2-9]
      *> portable: unverified
      *>---
      *> kb/Work PB5579 - §2002:14.8.47.2 SR9b "it is aligned on a byte boundary": B2 starts at bit 3 of BT. Expected: COBOL7353.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5579N09.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P5579N09.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(10).
       WORKING-STORAGE SECTION.
       01 W10 PIC X(10) VALUE "EXACT-TEN!".
       01 BT.
          05 B1 PIC 1(3) BIT.
          05 B2 PIC 1(8) BIT.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           WRITE FILE F FROM B2.
           CLOSE F.
           STOP RUN.
      *>--- test
      *> id: pb5640-write-file-bit-refmod-data-length
      *> rules: [SR-14.9.51.3-9, 2002-SR-14.8.47.2-9]
      *> portable: unverified
      *>---
      *> kb/Work PB5640 review R1-1. §2023:14.9.51.3 SR9a (and the 2002/2014 forms): a bit identifier-1 with the FILE phrase has subscripting and reference modification of only fixed-point numeric literals, the length included, at every edition, so B8(1:L) with the data-name L is refused. Expected: COBOL7353.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5640W01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P5640W01.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(1).
       WORKING-STORAGE SECTION.
       01 L PIC 9(2) VALUE 8.
       01 BG.
          05 B8 PIC 1(16) BIT VALUE B"1111111100000000".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           WRITE FILE F FROM B8(1:L).
           CLOSE F.
           STOP RUN.
