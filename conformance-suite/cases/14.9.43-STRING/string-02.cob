      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb88-string-into-refmod
      *> rules: [SR-14.9.43.3-4]
      *> portable: unverified
      *>---
      *> ISO 14.9.43.3 SR4: "Identifier-3 shall not be reference-modified." kb/Work PB88: this compiled clean and
      *> died at run time (a BoundUnsupported stage on illegal source); COBOL1651 at bind now.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB88NSTRRM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(10).
       PROCEDURE DIVISION.
           STRING "AB" DELIMITED SIZE INTO R(2:4).
           STOP RUN.
      *>--- test
      *> id: pb88-string-into-edited
      *> rules: [SR-14.9.43.3-5]
      *> portable: unverified
      *>---
      *> ISO 14.9.43.3 SR5: "Identifier-3 shall not reference an edited data item and shall not be described with
      *> the JUSTIFIED clause." Both halves: a numeric-edited receiver, and a JUSTIFIED one (the second was not
      *> checked at all). kb/Work PB88: COBOL1651 at bind (a run-time stage before).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB88NSTRED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC ZZ9.
       01 J PIC X(5) JUSTIFIED RIGHT.
       PROCEDURE DIVISION.
           STRING "1" DELIMITED SIZE INTO E.
           STRING "AB" DELIMITED SIZE INTO J.
           STOP RUN.
      *>--- test
      *> id: pb5607-string-pointer-binary-container
      *> rules: [SR-14.9.43.3-7]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> ISO 14.9.43.3 SR7: the pointer shall be "of sufficient size to
      *> contain a value equal to 1 plus the size of the data item
      *> referenced". R is 200 characters, so the pointer must hold 201.
      *> A COMP-5 item with PIC 99 owns its whole binary container,
      *> not its two PICTURE digits, so it holds 201 and is accepted:
      *> COMP-5 is not an ISO usage, so this is the implementor's
      *> choice recorded in docs/conformance/7/DOC-A.1-208.md (kb/Work
      *> R10), agreeing with GnuCOBOL 3.2.0. An unsigned BINARY-CHAR
      *> (one byte, 255) is accepted by 13.18.60.4 GR12 ("the
      *> implementor may allow a wider range"; kb/Work PB5607,
      *> PB6073). STRING moves ABC to positions 1-3, pointer 4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5607E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(200) VALUE SPACES.
       01 P PIC 99 COMP-5 VALUE 1.
       01 Q BINARY-CHAR UNSIGNED VALUE 1.
       01 D1 PIC 99.
       01 D2 PIC 99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STRING "ABC" DELIMITED BY SIZE INTO R WITH POINTER P.
           STRING "ABC" DELIMITED BY SIZE INTO R WITH POINTER Q.
           MOVE P TO D1.
           MOVE Q TO D2.
           DISPLAY D1 " " D2.
           GOBACK.
       END PROGRAM PB5607E.
      *>--- test
      *> id: pb5607-string-pointer-too-small
      *> rules: [SR-14.9.43.3-7]
      *> portable: unverified
      *>---
      *> ISO 14.9.43.3 SR7 (X3.23-1985 VI 6.25.3 SR5 is the same rule):
      *> "Identifier-4 shall be described as an elementary numeric
      *> integer data item of sufficient size to contain a value equal to
      *> 1 plus the size of the data item referenced by identifier-3."
      *> R is 10 characters long, so identifier-4 has to hold 11; P1 is
      *> PIC 9 and holds at most 9. Refused at bind (COBOL1651); it was
      *> accepted and the pointer truncated on store (kb/Work PB5607).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5607A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S1 PIC X(12) VALUE "ABCDEFGHIJKL".
       01 R PIC X(10).
       01 P1 PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STRING S1 DELIMITED BY SIZE INTO R WITH POINTER P1
             ON OVERFLOW DISPLAY "OVF"
             NOT ON OVERFLOW DISPLAY "NO-OVF" END-STRING.
           DISPLAY "[" R "] P1=" P1.
           STOP RUN.
      *>--- test
      *> id: pb5734-string-pointer-refmod
      *> rules: [SR-14.9.43.3-7]
      *> portable: unverified
      *>---
      *> ISO 14.9.43.3 SR7: "Identifier-4 shall be described as an
      *> elementary numeric integer data item". PT (2:1) is no integer
      *> data item: the unique data item a reference modification of a
      *> numeric item creates has class and category alphanumeric
      *> (ISO 8.4.3.3.4 GR6; X3.23-1985 IV 4.3.8.4.4 GR5). The binder
      *> read the base item's PICTURE through the reference
      *> modification and the generated C# failed to compile (CS1503);
      *> it is refused with COBOL1651 (kb/Work PB5734).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5734A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DST PIC X(10).
       01 PT PIC 99 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STRING "AB" DELIMITED BY SIZE INTO DST WITH POINTER PT (2:1).
           STOP RUN.
      *>--- test
      *> id: pb88-string-pointer-not-integer
      *> rules: [SR-14.9.43.3-7]
      *> portable: unverified
      *>---
      *> ISO 14.9.43.3 SR7: identifier-4 (the POINTER) "shall be described as an elementary numeric integer data
      *> item ... The symbol 'P' shall not be used" - a PIC 9V9 pointer is not one. kb/Work PB88: COBOL1651.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB88NSTRPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(10).
       01 P PIC 9V9 VALUE 1.
       PROCEDURE DIVISION.
           STRING "AB" DELIMITED SIZE INTO R WITH POINTER P.
           STOP RUN.
      *>--- test
      *> id: pb5607-string-unstring-pointer-fits
      *> rules: [SR-14.9.43.3-7, SR-14.9.48.3-6]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> ISO 14.9.43.3 SR7 and 14.9.48.3 SR6: identifier-4 / identifier-7
      *> shall be "of sufficient size to contain a value equal to 1 plus
      *> the size of the data item referenced". The BOUNDARY, accepted:
      *> R and SRC are 8 characters long, so the pointer has to hold 9,
      *> and PIC 9 does (kb/Work PB5607). GR: STRING moves ABC to
      *> positions 1-3 and leaves the pointer 4 (14.9.43.4 GR); UNSTRING
      *> examines AB, (3 characters) and leaves the pointer 4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5607D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(8) VALUE SPACES.
       01 P PIC 9 VALUE 1.
       01 SRC PIC X(8) VALUE "AB,CD   ".
       01 R1 PIC X(3).
       01 Q PIC 9 VALUE 1.
       01  P-E PIC X.
       01  Q-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STRING "ABC" DELIMITED BY SIZE INTO R WITH POINTER P.
           MOVE P TO P-E
           DISPLAY "[" R "] P=" P-E.
           UNSTRING SRC DELIMITED BY "," INTO R1 WITH POINTER Q.
           MOVE Q TO Q-E
           DISPLAY "[" R1 "] Q=" Q-E.
           EXIT PROGRAM.
       END PROGRAM PB5607D.
      *>--- test
      *> id: pb1181_string_unstring_screen_controls
      *> rules: [SR-14.9.43.3-8, SR-14.9.48.3-1, SR-14.9.48.3-4]
      *> accept: [85, 2002]
      *>---
      *> ISO 14.9.43.3 SR8 and 14.9.48.3 SR1 / SR4 (kb/Work PB1181, PB1182): the POSITIVE CONTROLS of the STRING /
      *> UNSTRING operand screens - every legal neighbour of a form the compiler now refuses must keep working, or the
      *> screens are over-rejecting. The refusals themselves are StringUnstringOperandScreenTests (every form, every
      *> edition) and the negative corpus.
      *>
      *> SR8: "Where identifier-1 or identifier-2 is an elementary numeric data item, it shall be described as an
      *> integer without the symbol 'P' in its picture character-string." N3 (PIC 9(3)) and D2 (PIC 9) are integers.
      *> SR4: "Numeric items shall not be specified with the symbol 'P'" - a V alone is not a P, so a PIC 9V9
      *> receiver stays legal.
      *> SR1: "Literal-1 and literal-2 shall be literals of the category alphanumeric or national and shall be
      *> neither a figurative constant that begins with the word ALL nor a zero-length literal." ALL "," is the ALL
      *> PHRASE followed by an ordinary literal-1, and SPACE is a figurative constant that does NOT begin with ALL.
      *> (The hexadecimal-literal neighbour, X"2C", is a COBOL-2002 literal format - kb/Work PB1545 - and lives
      *> in 2002/pb1545_hex_alphanumeric_literal.)
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE RULES (14.9.43.4 GR1/GR3, 14.9.48.4 GR3-GR11) - NOT FROM A RUN:
      *>   1) STRING N3 "-" "AB5CD" DELIMITED BY D2: each sending item is moved up to the first "5" it holds; N3 is
      *>      "123" (no 5), "-" has none, "AB5CD" stops before the 5 -> "123-AB".
      *>   2) UNSTRING "AB,,CD,EF" DELIMITED BY ALL ",": the run of commas is ONE delimiter -> AB / CD / EF.
      *>   3) UNSTRING "12,34" INTO NV (PIC 9V9) M (PIC 9(4)): "12" is moved as the integer 12 to 9V9, keeping the low
      *>      order digits -> 2.0, shown " 2.0"; "34" -> 34, shown "  34".
      *>   4) UNSTRING "AB,CD" DELIMITED BY "," into alphanumeric receivers: AB / CD.
      *>   5) UNSTRING "AB,CD5EF" DELIMITED BY "," OR "5": AB / CD / EF.
      *>   6) UNSTRING FUNCTION UPPER-CASE("a,b") DELIMITED BY ",": a function-identifier is an identifier-1 -> A / B.
      *>   7) UNSTRING "A   B" DELIMITED BY ALL SPACE: A / B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1181CTL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N3 PIC 9(3) VALUE 123.
       01 D2 PIC 9 VALUE 5.
       01 OUT1 PIC X(12) VALUE SPACES.
       01 S PIC X(12).
       01 A PIC X(4).
       01 B PIC X(4).
       01 C PIC X(4).
       01 NV PIC 9V9.
       01 M PIC 9(4).
       01  NV-E PIC Z9.9.
       01  M-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           STRING N3 "-" "AB5CD" DELIMITED BY D2 INTO OUT1.
           DISPLAY "1=[" OUT1 "]".
           MOVE "AB,,CD,EF" TO S.
           UNSTRING S DELIMITED BY ALL "," INTO A B C.
           DISPLAY "2=[" A "][" B "][" C "]".
           MOVE "12,34" TO S.
           UNSTRING S DELIMITED BY "," INTO NV M.
           MOVE NV TO NV-E
           MOVE M TO M-E
           DISPLAY "3=[" NV-E "][" M-E "]".
           MOVE "AB,CD" TO S.
           UNSTRING S DELIMITED BY "," INTO A B.
           DISPLAY "4=[" A "][" B "]".
           MOVE "AB,CD5EF" TO S.
           UNSTRING S DELIMITED BY "," OR "5" INTO A B C.
           DISPLAY "5=[" A "][" B "][" C "]".
           UNSTRING FUNCTION UPPER-CASE("a,b") DELIMITED BY ","
               INTO A B.
           DISPLAY "6=[" A "][" B "]".
           MOVE "A   B" TO S.
           UNSTRING S DELIMITED BY ALL SPACE INTO A B.
           DISPLAY "7=[" A "][" B "]".
           EXIT PROGRAM.
       END PROGRAM PB1181CTL.
      *>--- test
      *> id: l1_string_delimited_omitted_size
      *> rules: [SR-14.9.43.3-9]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.43.3 SR9 — a DELIMITED phrase omitted immediately
      *> preceding INTO implies DELIMITED BY SIZE for that final group.
      *> Each trailing phraseless sender holds a SPACE, the delimiter of
      *> the group before it, so a wrongly inherited delimiter (or any
      *> delimiter at all) would cut it short; SIZE moves it whole
      *> (§2023:14.9.43.4 GR3c. A phraseless run BEFORE a DELIMITED phrase
      *> is part of that phrase's group (the repeated sender group of
      *> the general format), so only the final group takes the
      *> implied SIZE.
      *> Every receiver starts as 20 '.'; GR7 leaves untouched positions
      *> as they were, and POINTER (GR6) ends one past the last char.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1STRDO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S1 PIC X(5) VALUE "AB CD".
       01 S2 PIC X(4) VALUE "EF G".
       01 S3 PIC X(3) VALUE "H I".
       01 R  PIC X(20).
       01 P  PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
      *> T1: S1 by SPACE -> "AB"; S3 implied SIZE -> "H I". P = 1+5.
           MOVE ALL "." TO R
           MOVE 1 TO P
           STRING S1 DELIMITED BY SPACE S3 INTO R WITH POINTER P
           DISPLAY "T1 [" R "] " P
      *> T2: two senders in the final phraseless group, both SIZE:
      *> "AB" + "EF G" + "H I". P = 1+9.
           MOVE ALL "." TO R
           MOVE 1 TO P
           STRING S1 DELIMITED BY SPACE S2 S3 INTO R WITH POINTER P
           DISPLAY "T2 [" R "] " P
      *> T3: no DELIMITED phrase anywhere — the only group immediately
      *> precedes INTO: "EF G" + "H I". P = 1+7.
           MOVE ALL "." TO R
           MOVE 1 TO P
           STRING S2 S3 INTO R WITH POINTER P
           DISPLAY "T3 [" R "] " P
      *> T4: S1 S2 form ONE group delimited by SPACE ("AB" + "EF"); S3
      *> alone is the final phraseless group, SIZE: "H I". P = 1+7.
           MOVE ALL "." TO R
           MOVE 1 TO P
           STRING S1 S2 DELIMITED BY SPACE S3 INTO R WITH POINTER P
           DISPLAY "T4 [" R "] " P
      *> T5: literal senders: "X Y" by " " -> "X"; "Z Z" SIZE. P = 1+4.
           MOVE ALL "." TO R
           MOVE 1 TO P
           STRING "X Y" DELIMITED BY " " "Z Z" INTO R WITH POINTER P
           DISPLAY "T5 [" R "] " P
           GOBACK.
       END PROGRAM L1STRDO.
