*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb4635_parenthesized_boolean_argument
*> rules: [AR-15.3-3, AR-15.45.3-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB4635 review R2-1. ISO §2023:8.4.3.2.3 SR8: "Argument-1 shall be an identifier, a literal, a boolean expression, or an
      *> arithmetic expression" (cite.py --check OK), and §2023:8.8.2 lists "a boolean expression enclosed in parentheses" among the
      *> boolean expressions (cite.py --check OK). So a class-boolean item written in grouping parentheses is a boolean expression, and
      *> §2023:15.45.3 AR1 ("Argument-1 shall be of class boolean.", cite.py --check OK) admits it exactly as it admits the bare item. The
      *> same written shape is also an arithmetic expression (§2023:8.8.1.1), whose operands must be numeric, which is why a parenthesized
      *> ALPHANUMERIC item is refused (pb4635-abs-parenthesized-alphanumeric) while a parenthesized BOOLEAN one is not.
      *>
      *> EXPECTED VALUES are the bit strings read as unsigned binary integers (§2023:15.45.4): BB = B"1010" is 10; BT = B"0110" is 6; the
      *> first occurrence of BE = B"0011" is 3; BOOLEAN-OF-INTEGER(2 4) is the 4-bit string 0010, 2; B"1001" is 9.
      *> The positions that take a data item or a literal and no boolean expression refuse the parenthesized item: LENGTH
      *> (pb4635-length-parenthesized-boolean-item) and CONCAT (§2023:15.18.3 AR1 "data items or literals", kb/Work PB4711;
      *> pb4711-concat-parenthesized-boolean-item). This program once asserted CONCAT((BB) "A") = 1010A; PB4711 overturned it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4635PARENBOOL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BB PIC 1(4) VALUE B"1010".
       01 BT PIC 1(4) USAGE BIT VALUE B"0110".
       01 BTAB.
          05 BE PIC 1(4) OCCURS 2 VALUE B"0011".
       01 R PIC 9(6).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION INTEGER-OF-BOOLEAN(BB)
           DISPLAY "BARE=" R
           COMPUTE R = FUNCTION INTEGER-OF-BOOLEAN((BB))
           DISPLAY "ITEM=" R
           COMPUTE R = FUNCTION INTEGER-OF-BOOLEAN(((BB)))
           DISPLAY "NESTED=" R
           COMPUTE R = FUNCTION INTEGER-OF-BOOLEAN((BT))
           DISPLAY "BIT=" R
           COMPUTE R = FUNCTION INTEGER-OF-BOOLEAN((BE(1)))
           DISPLAY "SUBSCRIPTED=" R
           COMPUTE R = FUNCTION INTEGER-OF-BOOLEAN
               ((FUNCTION BOOLEAN-OF-INTEGER(2 4)))
           DISPLAY "FUNCTION=" R
           COMPUTE R = FUNCTION INTEGER-OF-BOOLEAN((B"1001"))
           DISPLAY "LITERAL=" R
           COMPUTE R = FUNCTION INTEGER-OF-BOOLEAN((BB) B-AND BB)
           DISPLAY "AND=" R
           GOBACK.
       END PROGRAM PB4635PARENBOOL.
*>--- test
*> id: pb123_exception_file_global_fd
*> rules: [AR-15.3-4]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB123 — FUNCTION EXCEPTION-FILE naming a CONTAINER's GLOBAL FD from a contained program.
      *> ISO 13.18.30: the file-name of a GLOBAL FD is a global name, visible in every directly/indirectly
      *> contained program (13.18.27 GR1-2); 15.28.3 r1 admits "the name of a file connector that is
      *> specified in an FD statement". BindExceptionFileArg resolved against the program's OWN FD list while
      *> every other file-name site rides FilesByName (into which the binder merges containers' GLOBAL FDs),
      *> so this legal reference drew "not the name of a file connector" — the two-arm-dispatch shape. The
      *> never-touched connector answers 15.28.4 r2a's two spaces. The sweep's sibling rides along: the
      *> UNQUALIFIED LINAGE-COUNTER (8.4.3.14) in the contained program resolves to the container's GLOBAL
      *> LINAGE file — the only LINAGE file visible — instead of drawing "no file description entry contains
      *> a LINAGE clause" (the register's value is not pinned here; its RESOLUTION is the defect).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB123EF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-G ASSIGN TO "pb123ef.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F-G IS GLOBAL
           LINAGE IS 10 LINES.
       01 F-REC PIC X(10).
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB123IN"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB123IN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(2).
       PROCEDURE DIVISION.
       M-IN.
           MOVE FUNCTION EXCEPTION-FILE(F-G) TO R
           IF R = SPACES DISPLAY "EF OK" ELSE DISPLAY "EF BAD " R END-IF
           IF LINAGE-COUNTER >= 0
               DISPLAY "LC OK" ELSE DISPLAY "LC BAD" END-IF
           GOBACK.
       END PROGRAM PB123IN.
       END PROGRAM PB123EF.
*>--- test
*> id: pb5932-exception-file-glued-expression
*> rules: [AR-15.3-4]
*> portable: unverified
*>---
      *> ISO 15.28.3 rule 1: "Argument-1 is optional and when specified shall be the name of a file connector
      *> that is specified in an FD statement." The argument A - B is an arithmetic expression, not a name, even though
      *> its tokens glued together spell the file-name A-B. Listing step 6b's first build handed the whole argument to
      *> the name lookup, which keyed it by its glued text and bound the file (kb/Work PB5932 review round 1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5932GLUE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT A-B ASSIGN TO "pb5932glue.dat".
       DATA DIVISION.
       FILE SECTION.
       FD A-B.
       01 R PIC X(10).
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 1.
       01 B PIC 9 VALUE 1.
       01 S PIC X(40).
       PROCEDURE DIVISION.
           MOVE FUNCTION EXCEPTION-FILE (A - B) TO S
           STOP RUN.
*>--- test
*> id: pb63-exception-file-n-sd
*> rules: [AR-15.3-4]
*> portable: unverified
*>---
      *> ISO 15.29.3 rule 1: "Argument-1 is optional and when specified shall be the name of a file connector
      *> that is specified in an FD statement." The -N twin cites ITS OWN clause, 15.29.3 (word for word 15.28.3 rule 1); an SD is not an FD. Before PB63 the resolver matched the bare name only, so
      *> this compiled clean and answered rule 2a's two spaces. The file-connector-name argument form is 2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB63EFNSD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TF ASSIGN TO "pb63neg.dat".
       DATA DIVISION.
       FILE SECTION.
       SD TF.
       01 SREC PIC X(5).
       WORKING-STORAGE SECTION.
       01 L PIC 9(3).
       PROCEDURE DIVISION.
           COMPUTE L = FUNCTION LENGTH(FUNCTION EXCEPTION-FILE-N(TF))
           STOP RUN.
*>--- test
*> id: pb63-exception-file-no-fd
*> rules: [AR-15.3-4]
*> portable: unverified
*>---
      *> ISO 15.28.3 rule 1: "Argument-1 is optional and when specified shall be the name of a file connector
      *> that is specified in an FD statement." TF is SELECTed but has no FD entry at all - it is not "specified in an
      *> FD statement". (OTHER-FILE is an unrelated FD so the FILE SECTION is well-formed.) Before PB63 the resolver
      *> matched the bare name only, so
      *> this compiled clean and answered rule 2a's two spaces. The file-connector-name argument form is 2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB63EFNOFD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TF ASSIGN TO "pb63neg.dat".
       DATA DIVISION.
       FILE SECTION.
       FD OTHER-FILE.
       01 OREC PIC X(5).
       WORKING-STORAGE SECTION.
       01 L PIC 9(3).
       PROCEDURE DIVISION.
           COMPUTE L = FUNCTION LENGTH(FUNCTION EXCEPTION-FILE(TF))
           STOP RUN.
*>--- test
*> id: pb63-exception-file-sd
*> rules: [AR-15.3-4]
*> portable: unverified
*>---
      *> ISO 15.28.3 rule 1: "Argument-1 is optional and when specified shall be the name of a file connector
      *> that is specified in an FD statement." An SD is a sort-merge file DESCRIPTION, not an FD (13.5): the sort file is not a file connector in the 15.28 sense. Before PB63 the resolver matched the bare name only, so
      *> this compiled clean and answered rule 2a's two spaces. The file-connector-name argument form is 2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB63EFSD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TF ASSIGN TO "pb63neg.dat".
       DATA DIVISION.
       FILE SECTION.
       SD TF.
       01 SREC PIC X(5).
       WORKING-STORAGE SECTION.
       01 L PIC 9(3).
       PROCEDURE DIVISION.
           COMPUTE L = FUNCTION LENGTH(FUNCTION EXCEPTION-FILE(TF))
           STOP RUN.
*>--- test
*> id: pb63_exception_file_select_names
*> rules: [AR-15.3-4, AR-15.28.3-1, RV-15.28.4-1, RV-15.28.4-2, AR-15.29.3-1, RV-15.29.4-1, RV-15.29.4-2]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
      *> PB63 - FUNCTION EXCEPTION-FILE / EXCEPTION-FILE-N: the SELECT-spelled name and the "attempted access"
      *> rule. 15.28.4 r2 (the file-connector-name form): a) two alphanumeric spaces while the connector "has
      *> never been opened, attempted to be opened, or otherwise attempted to be accessed"; b) otherwise the
      *> two-character I-O status followed by "the file-name exactly as specified in the SELECT clause"
      *> (r1c/r2b). 9.1.13.1 names CLOSE, DELETE, OPEN, READ, REWRITE, START, UNLOCK and WRITE as the
      *> statements that set the I-O status, so a CLOSE on a never-opened connector (status 42) or a READ on
      *> one (47) IS an attempted access and r2b governs. 15.29.4 r1c/r2b are the national twins.
      *> ARG/ARGN: an EXTERNAL file SELECTed as MixedExtF, read to end-of-file: 10MixedExtF (11 positions,
      *>   the -N result measured through DISPLAY-OF and LENGTH). Before PB63 the display name was recovered
      *>   from the registry KEY (the uppercased external name: 10MIXEDEXTF).
      *> EFC/EFR/EFU: CLOSE Closed -> 42Closed; READ Readf -> 47Readf; Untouch is genuinely never accessed ->
      *>   two spaces (before PB63 only OPEN and DELETE FILE recorded an access, so EFC/EFR were two spaces).
      *> NOARG: the no-argument form after the READ at end-of-file under EC-I-O checking: 10MixedExtF (r1c).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB63EXCFILE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MixedExtF ASSIGN TO "pb63f1e.dat"
               ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS FS.
           SELECT Closed ASSIGN TO "pb63c.dat" FILE STATUS IS FS1.
           SELECT Readf ASSIGN TO "pb63r.dat" FILE STATUS IS FS2.
           SELECT Untouch ASSIGN TO "pb63u.dat" FILE STATUS IS FS3.
       DATA DIVISION.
       FILE SECTION.
       FD MixedExtF IS EXTERNAL.
       01 MREC PIC X(10).
       FD Closed.
       01 CREC PIC X(5).
       FD Readf.
       01 RREC PIC X(5).
       FD Untouch.
       01 UREC PIC X(5).
       WORKING-STORAGE SECTION.
       01 FS PIC XX EXTERNAL.
       01 FS1 PIC XX.
       01 FS2 PIC XX.
       01 FS3 PIC XX.
       01 L PIC 9(3).
       PROCEDURE DIVISION.
           OPEN OUTPUT MixedExtF
           MOVE "hello" TO MREC WRITE MREC
           CLOSE MixedExtF
           OPEN INPUT MixedExtF
           READ MixedExtF AT END CONTINUE END-READ
           READ MixedExtF AT END CONTINUE END-READ
           DISPLAY "FS=[" FS "]"
           DISPLAY "ARG=[" FUNCTION EXCEPTION-FILE(MixedExtF) "]"
           COMPUTE L = FUNCTION LENGTH(FUNCTION EXCEPTION-FILE-N(MixedExtF))
           DISPLAY "ARGN=[" FUNCTION DISPLAY-OF(FUNCTION EXCEPTION-FILE-N(MixedExtF)) "] " L
           CLOSE MixedExtF
           CLOSE Closed
           READ Readf AT END CONTINUE END-READ
           DISPLAY "FS1=[" FS1 "] FS2=[" FS2 "]"
           DISPLAY "EFC=[" FUNCTION EXCEPTION-FILE(Closed) "]"
           DISPLAY "EFR=[" FUNCTION EXCEPTION-FILE(Readf) "]"
           DISPLAY "EFU=[" FUNCTION EXCEPTION-FILE(Untouch) "]"
           DISPLAY "NFC=[" FUNCTION DISPLAY-OF(FUNCTION EXCEPTION-FILE-N(Closed)) "]"
           DISPLAY "NFU=[" FUNCTION DISPLAY-OF(FUNCTION EXCEPTION-FILE-N(Untouch)) "]"
           >>TURN EC-I-O CHECKING ON
           OPEN INPUT MixedExtF
           READ MixedExtF AT END CONTINUE END-READ
           READ MixedExtF AT END CONTINUE END-READ
           DISPLAY "NOARG=[" FUNCTION EXCEPTION-FILE "]"
           DISPLAY "NOARGN=[" FUNCTION DISPLAY-OF(FUNCTION EXCEPTION-FILE-N) "]"
           CLOSE MixedExtF
           STOP RUN.
       END PROGRAM PB63EXCFILE.
*>--- test
*> id: intrinsic-index-argument
*> rules: [AR-15.3-5, AR-15.44.3-1]
*> portable: unverified
*>---
      *> kb/Work R27 (ledger F82) - 8.5.2.1 Table 2 makes class INDEX distinct from class numeric,
      *> and 15.44.3 r1 requires class numeric - but an index DATA item's PicInfo carries category
      *> NUMERIC for storage, so it passed every class-numeric screen, and an index-NAME fell into
      *> the computed-operand-is-numeric arm: FUNCTION INTEGER(IX) computed the occurrence number
      *> silently. The usage-keyed CobolClass.Index arm now rejects both shapes.
      *>
      *> ⛔ THE TABLE IS SUBORDINATE TO T-G AND MUST STAY THAT WAY. §2023:13.18.38.3 SR1 (ALL FORMATS): "The OCCURS
      *> clause shall not be specified in a data description entry that: a) Has a level-number of 01, 66, 77, or
      *> 88". This fixture previously wrote `01 T PIC 9 OCCURS 3 TIMES INDEXED BY IX.`, which is ILLEGAL COBOL —
      *> a negative fixture must be legal in every respect EXCEPT the rule under test, or its rejection is not
      *> attributable to §2023:15.44.3 r1. WiseOwl COBOL does not enforce SR1a today (no level-01 OCCURS screen exists
      *> under src/), so the illegal form reached the class screen and passed for the wrong reason; it would
      *> change meaning the day that screen lands.
      *>   python scripts/spec/cite.py --check 13.18.38.3 "The OCCURS clause shall not be specified in a data
      *>   description entry that"  ->  OK  §2023:13.18.38.3 SR1  (Syntax rules)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R27NEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-G.
          05 T PIC 9 OCCURS 3 TIMES INDEXED BY IX.
       77 IX-ITEM USAGE INDEX.
       01 R PIC 9(9).
       PROCEDURE DIVISION.
           SET IX TO 2.
           SET IX-ITEM TO IX.
           COMPUTE R = FUNCTION INTEGER(IX-ITEM).
           COMPUTE R = FUNCTION INTEGER(IX).
           DISPLAY R.
           STOP RUN.
*>--- test
*> id: pb124-char-item-div-literal
*> rules: [AR-15.3-6]
*> portable: unverified
*>---
      *> ISO 15.3 type 6: "An arithmetic expression that will always result in an integer value or an
      *> integer data item shall be specified." I / 2 over an item is provably NOT always-integral (I = 3
      *> gives 1.5 - the witness the screen's soundness rests on); the old screen failed open on every
      *> computed operand (kb/Work PB124, AR-15.3-6).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB124NG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9(4) VALUE 6.
       01 S PIC 9V9 VALUE 1.5.
       01 RS PIC X(1).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION CHAR(I / 2) TO RS
           STOP RUN.
*>--- test
*> id: pb124-char-scaled-additive
*> rules: [AR-15.3-6]
*> portable: unverified
*>---
      *> ISO 15.3 type 6's expression alternative. S (scale 1) as a free additive term makes consecutive
      *> results 0.1 apart, so a non-integer value always exists (kb/Work PB124, AR-15.3-6). The cancelling
      *> shapes stay legal - S - S, S * 10 - and are pinned compiling in pb124_always_integral_zoo.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB124NG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9(4) VALUE 6.
       01 S PIC 9V9 VALUE 1.5.
       01 RS PIC X(1).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION CHAR(S + 1) TO RS
           STOP RUN.
*>--- test
*> id: pb124_always_integral_zoo
*> rules: [AR-15.3-6]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB124, PB5886 (AR-15.3-6) — always-integral shapes the 15.3 type-6 screen admits, pinned compiling
      *> AND running: a quotient by 2 is the product by 0.5 (its reciprocal terminates), so (I/2)*2 nets I's
      *> factor to 1; a product by a literal is exact, so S*10 cancels S's scale 1; S - S nets the scaled term
      *> to zero. The screen fails closed (kb/Work PB5886): a quotient by an item is no integer term, so I/I
      *> (a size error at I = 0) and 362880/D9 are refused (pb5886-item-quotients).
      *> Values hand-derived (CHAR returns the character at the given ordinal position; ORD("A")
      *> = 66 in the native collating sequence, so CHAR(66) = "A" and CHAR(65) = "@"): I = 6, (6/2)*2 + 60 = 66;
      *> 1.5*10 + 50 = 65; 1.5 - 1.5 + 66 = 66.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB124ZO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9(4) VALUE 6.
       01 S PIC 9V9 VALUE 1.5.
       01 RS PIC X(1).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION CHAR((I / 2) * 2 + 60) TO RS
           IF RS = "A" DISPLAY "DIV2 OK" ELSE DISPLAY "DIV2 BAD " RS
           END-IF
           MOVE FUNCTION CHAR(S * 10 + 50) TO RS
           IF RS = "@" DISPLAY "CANC OK" ELSE DISPLAY "CANC BAD " RS
           END-IF
           MOVE FUNCTION CHAR(S - S + 66) TO RS
           IF RS = "A" DISPLAY "NET0 OK" ELSE DISPLAY "NET0 BAD " RS
           END-IF
           GOBACK.
END PROGRAM PB124ZO.
*>--- test
*> id: pb4709-abs-non-integral-expression
*> rules: [AR-15.3-6]
*> portable: unverified
*>---
      *> PB4709 (the refusal that bounds pb4709_integer_expression_argument) - ISO §2023:15.7.1 (cite.py --check 15.7.1 OK): ABS of a
      *> NUMERIC argument is a NUMERIC function. S2 + 1 over PIC 9V9 is an arithmetic expression that does NOT always result in an
      *> integer (§2023:15.3 AR6; S2 = 2.5 gives 3.5), so ABS(S2 + 1) stays on the Numeric row, and FACTORIAL's integer argument position
      *> (§2023:15.36.3 AR1) bars a numeric function (§2023:8.4.3.2.3 SR11) whatever this reference would yield - COBOL1627.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB4709NONINT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S2    PIC 9V9 VALUE 2.5.
       01 T     PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE T = FUNCTION FACTORIAL(FUNCTION ABS(S2 + 1))
           STOP RUN.
