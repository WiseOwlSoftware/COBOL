*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1277-record-contains-national-larger
*> rules: [GR-13.18.43.4-1, GR-13.18.43.4-3]
*> portable: unverified
*>---
      *> kb/Work PB1277 -- ISO 13.18.43.3 SR3 (FORMAT 1): "No record description entry
      *> for the file may specify a number of bytes greater than integer-1", and
      *> 13.18.43.4 GR3 counts that size in bytes "regardless of the types of
      *> characters used". F-REC is PIC N(10): ten national character positions of
      *> two bytes each (determination D-N1) = 20 bytes, greater than integer-1 = 10.
      *> Until PB1277 the size was counted in character positions (10) and this
      *> program compiled clean.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1277N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb1277n1.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD CONTAINS 10 CHARACTERS.
       01  F-REC PIC N(10).
       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT F
           CLOSE F
           STOP RUN.
*>--- test
*> id: pb1036-sort-merge-turn-at-85
*> rules: [GR-13.18.43.4-14]
*> portable: unverified
*>---
      *> kb/Work PB1036 -- the checked half of ISO 14.9.40.4 GR9 / GR10 / GR12 b) and
      *> 14.9.24.4 GR6 / GR7 / GR8 / GR12 below the edition that introduced the
      *> exception-checking model: the TURN directive (7.3.25) and the EC-SORT-MERGE
      *> exception-names are COBOL-2002, so a COBOL-85 program cannot enable them; the
      *> refusal is the directive's own edition gate.
      >>TURN EC-SORT-MERGE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1036N85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT G-OUT ASSIGN TO "pb1036n85.dat".
           SELECT SF ASSIGN TO "pb1036n85.srt".
       DATA DIVISION.
       FILE SECTION.
       FD G-OUT.
       01 G-REC PIC X(3).
       SD SF.
       01 SF-REC PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT G-OUT.
           SORT SF ON ASCENDING KEY SF-REC
               INPUT PROCEDURE IS FEED GIVING G-OUT.
           STOP RUN.
       FEED.
           MOVE "QQQ" TO SF-REC.
           RELEASE SF-REC.
*>--- test
*> id: pb1036_sort_merge_statement_ec
*> rules: [GR-13.18.43.4-14, GR-13.18.43.4-19, GR-14.6.13.1.3-2, GR-14.9.24.4-6, GR-14.9.24.4-7, GR-14.9.24.4-8, GR-14.9.24.4-12, GR-14.9.40.4-9, GR-14.9.40.4-10, GR-14.9.40.4-12, GR-14.9.40.4-13]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB1036 -- the sort-merge STATEMENT exception conditions, CHECKED.
      *> ISO 14.9.40.4 GR9 a)/c): "If the file referenced by file-name-2 [-3] is in an
      *> open mode when this phase commences, the EC-SORT-MERGE-FILE-OPEN exception
      *> condition is set to exist". 14.9.24.4 GR7/GR12: at the start of execution of
      *> the MERGE statement no USING/GIVING file shall be in the open mode, "otherwise
      *> the EC-SORT-MERGE-FILE-OPEN exception condition is set to exist and the
      *> execution of the MERGE statement terminates". 14.9.24.4 GR6: USING records
      *> not in KEY order -> EC-SORT-MERGE-SEQUENCE. 14.9.40.4 GR10: a format 1 SORT
      *> executed in the range of an input procedure -> EC-SORT-MERGE-ACTIVE.
      *> 13.18.43.4 GR14 b): a RELEASE whose record size is outside the RECORD
      *> VARYING range -> EC-SORT-MERGE-RELEASE, the RELEASE is unsuccessful.
      *> 14.9.40.4 GR12 b): a USING record larger than the largest record of the
      *> sort file -> EC-SORT-MERGE-RELEASE, the SORT is terminated. (Not reachable
      *> from source here: 14.9.40.3 SR5 refuses, at compile time, a USING file
      *> that describes a record larger than the sort file's, so the check is
      *> pinned by Unit SortMergeStatementEcTests.ImplicitRelease_TestsTheReadSize.)
      *> All are Table 13 Fatal. 14.6.13.1.3 2): "If the executed statement is a
      *> MERGE or SORT statement, then the rules for those statements apply" -- the
      *> declarative runs and the statement is terminated; the run unit continues
      *> (docs/CONFORMANCE.md 3, D-SMA), so D-V completes NORMALLY and still returns.
      *> ONLY AT 2023: item 2) is new in 2023 (kb/Work PB5612, VCR row 7.133); the
      *> 2014 and 2002 fatal-exception procedures run the declarative and then
      *> terminate the run unit, so this program is a 2023 witness and the
      *> per-edition goldens are pb5612_*_by_edition.
      *> The EC-I-O family now reaches the implicit transfers too (GR12 a).
      *>
      *> DERIVATION OF THE EXPECTED OUTPUT, in execution order --
      *>   SM=EC-SORT-MERGE-FILE-OPEN  A: G-OUT is open when phase c) commences;
      *>                               FEED-A released QQQ, nothing is written.
      *>   A GS=00                     the test precedes the implicit OPEN, so GS
      *>                               still holds the program's own OPEN status.
      *>   SM=EC-SORT-MERGE-FILE-OPEN  B: M-A is open at the start of the MERGE.
      *>   B
      *>   SM=EC-SORT-MERGE-SEQUENCE   C: M-A holds BBB then AAA; OUT-C never runs.
      *>   C
      *>   SM=EC-SORT-MERGE-ACTIVE     E: FEED-E PERFORMs INNER-E, which executes a
      *>                               SORT (GR10's range is the EXECUTED one - a
      *>                               SORT WRITTEN in the input procedure is
      *>                               refused at compile time, 14.9.40.3 SR3, so
      *>                               the inner SORT lives in a paragraph outside
      *>                               it); the inner SORT is terminated (FEED-2
      *>                               never runs) and the declarative completes
      *>                               normally.
      *>   E-IN                        FEED-E continues and releases AAA.
      *>   R=AAA / R=BBB               the OUTER sort is intact.
      *>   E
      *>   F0                          a RELEASE of a 3-byte record outside any SORT:
      *>                               EC-FLOW-RELEASE is not enabled, 3 is in range.
      *>   RS=EC-SORT-MERGE-RELEASE    F: VLEN 9 is outside 2 TO 5.
      *>   F
      *>   IO=EC-I-O-LOGIC-ERROR       G: the MERGE terminated in C closed its USING
      *>   G MAS=42                    file M-A (14.9.24.4 GR6 "all files associated
      *>                               with the MERGE statement are closed"; GR7c had
      *>                               deferred that CLOSE past the output procedure),
      *>                               so the program's CLOSE of a connector not in an
      *>                               open mode is unsuccessful, '42' (14.9.6.4 GR1).
      *>   IO=EC-I-O-PERMANENT-ERROR   H: the implicit OPEN of the missing file '35'.
      *>   H US=35
      >>TURN EC-SORT-MERGE EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1036SM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT G-OUT ASSIGN TO "pb1036-g.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS GS.
           SELECT M-A ASSIGN TO "pb1036-a.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS MAS.
           SELECT M-B ASSIGN TO "pb1036-b.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT U-MISS ASSIGN TO "pb1036-missing.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS US.
           SELECT SF ASSIGN TO "pb1036-f.srt".
           SELECT S2 ASSIGN TO "pb1036-2.srt".
           SELECT VF ASSIGN TO "pb1036-v.srt".
       DATA DIVISION.
       FILE SECTION.
       FD G-OUT.
       01 G-REC PIC X(3).
       FD M-A.
       01 A-REC PIC X(3).
       FD M-B.
       01 B-REC PIC X(3).
       FD U-MISS.
       01 U-REC PIC X(3).
       SD SF.
       01 SF-REC PIC X(3).
       SD S2.
       01 S2-REC PIC X(3).
       SD VF RECORD IS VARYING IN SIZE FROM 2 TO 5 CHARACTERS
             DEPENDING ON VLEN.
       01 VF-REC.
          05 VF-K PIC X(2).
          05 FILLER PIC X(3).
       WORKING-STORAGE SECTION.
       01 GS    PIC XX.
       01 MAS   PIC XX.
       01 US    PIC XX.
       01 VLEN  PIC 99.
       01 WS-EOF PIC 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-V SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-FILE-OPEN
               EC-SORT-MERGE-SEQUENCE EC-SORT-MERGE-ACTIVE.
       D-V-P.
           DISPLAY "SM=" FUNCTION EXCEPTION-STATUS.
       D-R SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-RELEASE.
       D-R-P.
           DISPLAY "RS=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       D-IO SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O.
       D-IO-P.
           DISPLAY "IO=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT M-A M-B.
           MOVE "BBB" TO A-REC.
           WRITE A-REC.
           MOVE "AAA" TO A-REC.
           WRITE A-REC.
           MOVE "CCC" TO B-REC.
           WRITE B-REC.
           CLOSE M-A M-B.
      *> A -- SORT GIVING a file the program holds open.
           OPEN OUTPUT G-OUT.
           SORT SF ON ASCENDING KEY SF-REC
               INPUT PROCEDURE IS FEED-A GIVING G-OUT.
           DISPLAY "A GS=" GS.
           CLOSE G-OUT.
      *> B -- MERGE USING a file the program holds open.
           OPEN INPUT M-A.
           MERGE S2 ON ASCENDING KEY S2-REC
               USING M-A M-B GIVING G-OUT.
           DISPLAY "B".
           CLOSE M-A.
      *> C -- MERGE USING a file out of KEY order.
           MERGE S2 ON ASCENDING KEY S2-REC
               USING M-A M-B OUTPUT PROCEDURE IS OUT-C.
           DISPLAY "C".
      *> E -- a SORT executed in the range of an input procedure.
           MOVE 0 TO WS-EOF.
           SORT SF ON ASCENDING KEY SF-REC
               INPUT PROCEDURE IS FEED-E OUTPUT PROCEDURE IS OUT-E.
           DISPLAY "E".
      *> F -- RELEASE statements, in range and out of range.
           MOVE "BBBBB" TO VF-REC.
           MOVE 3 TO VLEN.
           RELEASE VF-REC.
           DISPLAY "F0".
           MOVE "CCCCC" TO VF-REC.
           MOVE 9 TO VLEN.
           RELEASE VF-REC.
           DISPLAY "F".
      *> G -- the MERGE of C was terminated by GR6: its USING file M-A is closed.
           CLOSE M-A.
           DISPLAY "G MAS=" MAS.
      *> H -- EC-I-O on the implicit OPEN of a USING file.
           SORT SF ON ASCENDING KEY SF-REC
               USING U-MISS OUTPUT PROCEDURE IS OUT-C.
           DISPLAY "H US=" US.
           GOBACK.
       FEED-A.
           MOVE "QQQ" TO SF-REC.
           RELEASE SF-REC.
       FEED-E.
           MOVE "BBB" TO SF-REC.
           RELEASE SF-REC.
           PERFORM INNER-E.
           DISPLAY "E-IN".
           MOVE "AAA" TO SF-REC.
           RELEASE SF-REC.
       FEED-2.
           DISPLAY "FEED-2 MUST NOT RUN".
       OUT-E.
           PERFORM UNTIL WS-EOF = 1
               RETURN SF
                   AT END MOVE 1 TO WS-EOF
                   NOT AT END DISPLAY "R=" SF-REC
               END-RETURN
           END-PERFORM.
       OUT-C.
           DISPLAY "OUT-C MUST NOT RUN".
       INNER-E.
           SORT S2 ON ASCENDING KEY S2-REC
               INPUT PROCEDURE IS FEED-2 OUTPUT PROCEDURE IS OUT-C.
END PROGRAM PB1036SM.
*>--- test
*> id: pb1276_varying_unstated_max_dynamic
*> rules: [GR-13.18.43.4-5, GR-13.18.43.4-10]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB1276 -- the unstated maximum of a variable-length file is ONE
      *> quantity, whether the RECORD clause is written without integer-3 or implied.
      *> Until PB1276 the explicit clause took the record AREA's character width,
      *> which leaves out a DYNAMIC LENGTH member, while the implied clause took the
      *> descriptions' maximum: F2 and F3 below answered 44 to the record F4 wrote.
      *>
      *> RULES (each run through scripts/spec/cite.py --check) --
      *>   13.18.43.4 GR10   "If integer-3 is not specified, the maximum number of
      *>                     bytes to be contained in any record of the file is
      *>                     equal to the greatest number of bytes described for a
      *>                     record in that file".
      *>   13.18.43.4 GR8 b) "The maximum number of table elements described in the
      *>                     record is used"; a dynamic-length item counts at its
      *>                     maximum size (8.5.1.10.1): LIMIT 20 = 20 bytes.
      *>   13.18.43.4 GR14 a) a record outside [integer-2, integer-3]: status 44
      *>                     (9.1.13.7 4)).
      *>
      *> DERIVATION -- every record here is A (3 bytes) + D (at most 20) = 23 bytes
      *> at its greatest, so GR10's maximum is 23 for all three files.
      *>   F2 (explicit clause, DEPENDING ON L): L=17 is in range: F2-17=00; L=23 is
      *>        the maximum: F2-23=00; L=24 exceeds it: F2-24=44.
      *>   F3 (explicit clause, no DEPENDING): the record's own 17 bytes (GR13 b):
      *>        F3=00.
      *>   F4 (no RECORD clause; D-FRA (iv) implies Format 2): F4=00 -- the same
      *>        answer as F3, because it is the same rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1276VM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F2 ASSIGN TO "pb1276vm2.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT F3 ASSIGN TO "pb1276vm3.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT F4 ASSIGN TO "pb1276vm4.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F2 RECORD IS VARYING IN SIZE DEPENDING ON L.
       01  R2.
           05 A2 PIC X(3).
           05 D2 PIC X DYNAMIC LENGTH LIMIT 20.
       FD  F3 RECORD IS VARYING IN SIZE.
       01  R3.
           05 A3 PIC X(3).
           05 D3 PIC X DYNAMIC LENGTH LIMIT 20.
       FD  F4.
       01  R4.
           05 A4 PIC X(3).
           05 D4 PIC X DYNAMIC LENGTH LIMIT 20.
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  L PIC 99.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F2
           MOVE "AAA" TO A2
           MOVE "12345678901234" TO D2
           MOVE 17 TO L
           WRITE R2
           DISPLAY "F2-17=" FS
           MOVE 23 TO L
           WRITE R2
           DISPLAY "F2-23=" FS
           MOVE 24 TO L
           WRITE R2
           DISPLAY "F2-24=" FS
           CLOSE F2
           OPEN OUTPUT F3
           MOVE "AAA" TO A3
           MOVE "12345678901234" TO D3
           WRITE R3
           DISPLAY "F3=" FS
           CLOSE F3
           OPEN OUTPUT F4
           MOVE "AAA" TO A4
           MOVE "12345678901234" TO D4
           WRITE R4
           DISPLAY "F4=" FS
           CLOSE F4
           GOBACK.
END PROGRAM PB1276VM.
*>--- test
*> id: pb345-fd-varying-no-maximum
*> rules: [SR-13.18.43.3-1]
*> portable: unverified
*>---
*> The SECOND arm of COBOL1836, and the one a RECORD-clause-presence test alone would
*> miss: the clause is written, and still establishes no maximum. ISO/IEC 1989:2023
*> §2023:14.9.30.4 GR6 sizes the implied record description by "the maximum size established
*> by the RECORD clause"; a format-2 RECORD IS VARYING with no TO phrase leaves that to
*> §2023:13.18.43.4 GR10 -- "If integer-3 is not specified, the maximum number of bytes to be
*> contained in any record of the file is equal to the greatest number of bytes described
*> for a record in that file." -- and this file describes no record at all.
*> kb/Work PB345 -> COBOL1836.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB345N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb345n2.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 RECORD IS VARYING IN SIZE FROM 5 CHARACTERS.
       WORKING-STORAGE SECTION.
       01  W PIC X(10).
       PROCEDURE DIVISION.
           OPEN INPUT F1.
           READ F1 INTO W AT END CONTINUE END-READ.
           CLOSE F1.
           STOP RUN.
*>--- test
*> id: pb721-record-bytes-below-2023
*> rules: [SR-13.18.43.3-2]
*> portable: unverified
*>---
*> The BYTES spelling of the RECORD clause's { BYTES | CHARACTERS } brace group is a COBOL-2023
*> ADDITION, and below 2023 it is refused by name (COBOL0900, the introduction band).
*> THE EDITION FACT IS DERIVED, NOT ASSUMED. Annex E.3.3 item 13 lists BYTES among the words that
*> "have either been added to the list of context-sensitive words or the context in which they
*> are reserved has been expanded" - an OR - and 8.10 gives BYTES exactly ONE construct, the
*> "RECORD clause", so there is no earlier context for 2023 to have EXPANDED and the first arm is
*> the one that applies: the spelling did not exist below 2023. SECONDS sits in the same item-13
*> list and CONTINUE AFTER ... SECONDS is gated the same way.
*> The CHARACTERS spelling of the very same clause predates 2023 and draws nothing, which is
*> what conformance-suite/cases/13.18.43-RECORD/pb721_zero_length_record_2002.cob compiles; and the WORD stays a
*> user-defined word at every edition, which conformance-suite/cases/_unassigned/pb721_bytes_user_word_85.cob
*> compiles. Together those three programs say exactly what is gated and what is not.
*> kb/Work PB721.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB721BYGATE.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "pb721bygate.dat"
        ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD CONTAINS 10 BYTES.
01 F-REC PIC X(10).
PROCEDURE DIVISION.
MAIN.
    OPEN INPUT F
    CLOSE F
    STOP RUN.
*>--- test
*> id: pb721_record_bytes_synonym
*> rules: [SR-13.18.43.3-2, SR-13.18.43.3-3, SR-13.18.43.3-9, FMT-13.18.43.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO 13.18.43.3 SR2: "The words BYTES and CHARACTERS are synonymous and may be
      *> used interchangeably." All three general formats of 13.18.43.2 print the same
      *> { BYTES | CHARACTERS } brace group, so the permission covers the fixed clause,
      *> the VARYING clause and the CONTAINS m TO n clause alike - and this program
      *> writes BYTES in all three.
      *>
      *> Until kb/Work PB721 the word had no lexer token at all and the grammar admitted
      *> only CHARACTERS, so every one of these lines was refused COBOL1970 ("'BYTES'
      *> is not a clause of the file description entry") - legal COBOL-2023, rejected.
      *>
      *> !! THIS GOLDEN IS 2023-ONLY BY RULE, NOT BY HABIT. The BYTES spelling is a
      *> COBOL-2023 ADDITION: Annex E.3.3 item 13 lists BYTES among the words "added to
      *> the list of context-sensitive words or the context in which they are reserved
      *> has been expanded", and 8.10 gives BYTES exactly ONE construct - the RECORD
      *> clause - so there is no earlier context for the second arm to name. Below 2023
      *> it is refused COBOL0900; that is
      *> conformance-suite/cases/13.18.43-RECORD/pb721-record-bytes-below-2023.cob.
      *>
      *> THE COMPLEMENT IS THE OTHER HALF OF THE RULE, and it is why WS-BYTES is here.
      *> 8.10 lists BYTES as a CONTEXT-SENSITIVE word whose construct is the "RECORD
      *> clause", and 8.10's own sentence says what that means: "If a context-sensitive
      *> word is used where the context-sensitive word is permitted in the general
      *> format, the word is treated as a keyword; otherwise it is treated as a
      *> user-defined word." It is absent from 8.9's reserved-word list at every
      *> supported edition, so `01 WS-BYTES` and a table named BYTES are legal source
      *> that a hard keyword would have broken. That half is edition-INVARIANT, and its
      *> COBOL-85 witness is conformance-suite/cases/_unassigned/pb721_bytes_user_word_85.cob: the
      *> clause is gated, the word is not.
      *>
      *> EXPECTED VALUES: the clauses are declarations, so the observable is that the
      *> three files compile and round-trip their records exactly as the CHARACTERS
      *> spelling does - F1 writes and reads back a 10-byte record ('00'/'00'), F2 a
      *> 4-byte variable-length one whose length register reads back 0004 per 13.18.43.4
      *> GR15, and the user word named BYTES still holds and subscripts its own data.
      *> kb/Work PB721.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB721-BYTES.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb721by1.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS WS-ST.
           SELECT F2 ASSIGN TO "pb721by2.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS WS-ST.
           SELECT F3 ASSIGN TO "pb721by3.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 RECORD CONTAINS 10 BYTES.
       01  F1-REC PIC X(10).
       FD  F2 RECORD IS VARYING IN SIZE FROM 1 TO 8 BYTES
               DEPENDING ON WS-LEN.
       01  F2-REC PIC X(8).
       FD  F3 RECORD CONTAINS 4 TO 12 BYTES.
       01  F3-REC PIC X(12).
       WORKING-STORAGE SECTION.
       01  WS-ST    PIC XX.
       01  WS-LEN   PIC 9(4) VALUE 0.
       01  WS-BYTES PIC X(6) VALUE "USERWD".
       01  WS-TAB.
           05  BYTES OCCURS 3 TIMES PIC X.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F1
           MOVE "ABCDEFGHIJ" TO F1-REC
           WRITE F1-REC
           DISPLAY "F1 W=" WS-ST
           CLOSE F1
           MOVE SPACES TO F1-REC
           OPEN INPUT F1
           READ F1 AT END CONTINUE END-READ
           DISPLAY "F1 R=" WS-ST " [" F1-REC "]"
           CLOSE F1

           MOVE 4 TO WS-LEN
           MOVE "WXYZ" TO F2-REC
           OPEN OUTPUT F2
           WRITE F2-REC
           DISPLAY "F2 W=" WS-ST
           CLOSE F2
           MOVE 99 TO WS-LEN
           OPEN INPUT F2
           READ F2 AT END CONTINUE END-READ
           DISPLAY "F2 R=" WS-ST " LEN=" WS-LEN
           CLOSE F2

           OPEN OUTPUT F3
           MOVE "HELLO-WORLD!" TO F3-REC
           WRITE F3-REC
           DISPLAY "F3 W=" WS-ST
           CLOSE F3

           MOVE "PQR" TO WS-TAB
           DISPLAY "USER=" WS-BYTES " " BYTES(1) BYTES(2) BYTES(3)
           GOBACK.
END PROGRAM PB721-BYTES.
*>--- test
*> id: pb1562-record-contains-limit-one-over
*> rules: [SR-13.18.43.3-3]
*> portable: unverified
*>---
*> kb/Work PB1562 - the BOUNDARY of ISO 1989 §2023:13.18.43.3 SR3 ("No record description entry for the file may specify a
*> number of bytes greater than integer-1"): the dynamic members' LIMITs plus the fixed member make 10 + 3 + 8 = 21 bytes,
*> ONE over integer-1 = 20, so the entry is refused; the same entry with LIMIT 9 on the first member (exactly 20) is the
*> positive golden conformance-suite/cases/13.18.43-RECORD/pb1562_variable_group_under_fixed_record_clause.cob. A dynamic-length item counts at
*> its maximum size, the smallest of its LIMIT, its prefixed usage's largest integer and the implementor maximum (§2023:8.5.1.10.1).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1562L1.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "pb1562l1.dat"
        ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD CONTAINS 20 CHARACTERS.
01 R.
   05 A  PIC X DYNAMIC LENGTH LIMIT 10.
   05 KY PIC X(3).
   05 C  PIC X DYNAMIC LENGTH LIMIT 8.
PROCEDURE DIVISION.
MAIN.
    OPEN INPUT F
    CLOSE F
    STOP RUN.
*>--- test
*> id: pb1562-record-contains-unbounded-dynamic
*> rules: [SR-13.18.43.3-3]
*> portable: unverified
*>---
*> kb/Work PB1562 - ISO 1989 §2023:13.18.43.3 SR3: "No record description entry for the file may specify a number of
*> bytes greater than integer-1." The maximum number of bytes a record description specifies is GR8 b)'s (§2023:13.18.43.4),
*> and a dynamic-length item's maximum is the smallest of its LIMIT phrase, the largest integer its prefixed usage can
*> store, and the implementor maximum (§2023:8.5.1.10.1; DOC-A.1-62: 1,073,741,791 characters). Neither dynamic member
*> here carries a LIMIT, so the record may describe more than a billion bytes and RECORD CONTAINS 20 cannot hold it.
*> The screen used to skip every record holding a dynamic-length item, so this entry compiled clean and its records
*> read back as one member holding the whole block. The DYNAMIC LENGTH clause is COBOL-2014 (§2023:8.5.1.10), so the
*> rule has nothing to say below it; the same entry with LIMIT phrases that fit is the positive golden
*> conformance-suite/cases/13.18.43-RECORD/pb1562_variable_group_under_fixed_record_clause.cob.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1562UN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "pb1562un.dat"
        ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F RECORD CONTAINS 20 CHARACTERS.
01 R.
   05 A  PIC X DYNAMIC LENGTH.
   05 KY PIC X(3).
   05 C  PIC X DYNAMIC LENGTH.
PROCEDURE DIVISION.
MAIN.
    OPEN INPUT F
    CLOSE F
    STOP RUN.
*>--- test
*> id: pb1562_variable_group_under_fixed_record_clause
*> rules: [SR-13.18.43.3-3]
*> accept: [2014]
*> portable: unverified
*>---
      *> ISO 1989:2014 §2023:13.18.43 (RECORD clause Format 1) over a VARIABLE-LENGTH GROUP record (§2023:8.5.1.12.1).
      *> The record below holds two DYNAMIC LENGTH members around a fixed one, inside a file described with the
      *> fixed-length clause RECORD CONTAINS 20 CHARACTERS. It is LEGAL: §2023:13.18.43.3 SR3 - "No record description entry
      *> for the file may specify a number of bytes greater than integer-1" - bounds the description by its
      *> MAXIMUM (§2023:13.18.43.4 GR8b, by the determination D-FRA (iv) that a dynamic-length item counts at its maximum size) - that maximum is its LIMIT (§2023:8.5.1.10.1): 9 + 3 + 8 = 20
      *> bytes, EXACTLY integer-1 (the negative pb1562-record-contains-limit-one-over has 10 + 3 + 8 = 21). (Without the LIMIT phrases the maximum is the implementor's, 1,073,741,791 characters per
      *> item, and the entry is refused by SR3 - conformance-suite/cases/13.18.43-RECORD/pb1562-record-contains-unbounded-dynamic.cob.)
      *> A variable-length group "behaves in all respects as though it were in fact contiguous with its neighbors"
      *> (§2023:8.5.1.11.2), so each record is the concatenation of its members as they stand at the WRITE, and a READ
      *> makes that very record available again: every member takes back exactly the characters it was written
      *> with. The standard leaves the physical form to the implementor (§2023:13.18.43.4 GR2: "The size of records on
      *> physical storage media may be different due to control information required by the operating
      *> environment"); docs/CONFORMANCE.md D-FRA (vi) fixes it for a FIXED-length file. The contiguous image alone
      *> cannot be inverted with two variable members ("AAA" "KEY" "CCCC" and "AAAK" "EYC" "CCC" are the same ten
      *> characters), and a Format 1 file is plain 20-byte blocks (GR6: no frame can carry a table that a second
      *> program describing the file as PIC X(20) would not misread), so each member sits at the position it has
      *> at its maximum size, space padded, and a READ takes it back at that width and drops the padding. Before
      *> kb/Work PB1562 the first record came back as A=[AAAKEYCCCC       ] KY=[   ] C=[].
      *>
      *> WHY EACH LEG CAN FAIL: the members are overwritten with junk before every READ, so a value that is right
      *> can only have come from the file. R1 has both variable members non-empty; R2 shifts the boundary (1 and 6
      *> characters, the same fixed member in a different place); R3 has BOTH variable members empty, the minimum
      *> the description describes (3 bytes).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1562FX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb1562fx.dat" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD CONTAINS 20 CHARACTERS.
       01  R.
           05 A  PIC X DYNAMIC LENGTH LIMIT 9.
           05 KY PIC X(3).
           05 C  PIC X DYNAMIC LENGTH LIMIT 8.
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           MOVE "AAA" TO A.
           MOVE "KEY" TO KY.
           MOVE "CCCC" TO C.
           WRITE R.
           DISPLAY "W1 " FS.
           MOVE "B" TO A.
           MOVE "K2K" TO KY.
           MOVE "DDDDDD" TO C.
           WRITE R.
           DISPLAY "W2 " FS.
           MOVE "" TO A.
           MOVE "K3K" TO KY.
           MOVE "" TO C.
           WRITE R.
           DISPLAY "W3 " FS.
           CLOSE F.
           OPEN INPUT F.
           MOVE "ZZZZZZZZ" TO A.
           MOVE "???" TO KY.
           MOVE "Y" TO C.
           READ F.
           DISPLAY "R1 A=[" A "] KY=[" KY "] C=[" C "] " FS.
           MOVE "ZZZZZZZZ" TO A.
           MOVE "???" TO KY.
           MOVE "Y" TO C.
           READ F.
           DISPLAY "R2 A=[" A "] KY=[" KY "] C=[" C "] " FS.
           MOVE "ZZZZZZZZ" TO A.
           MOVE "???" TO KY.
           MOVE "Y" TO C.
           READ F.
           DISPLAY "R3 A=[" A "] KY=[" KY "] C=[" C "] " FS.
           CLOSE F.
           GOBACK.
END PROGRAM PB1562FX.
*>--- test
*> id: pb1880_variable_group_under_fixed_record_clause_indexed
*> rules: [SR-13.18.43.3-3]
*> accept: [2014]
*> portable: unverified
*>---
      *> ISO 1989:2014 §2023:13.18.43 (RECORD clause Format 1) over a VARIABLE-LENGTH GROUP record (§2023:8.5.1.12.1) in an INDEXED
      *> file: the indexed sibling of pb1562_variable_group_under_fixed_record_clause (record sequential) and of its relative
      *> twin. The record holds two DYNAMIC LENGTH members around the RECORD KEY, in a file described with RECORD CONTAINS
      *> 20 CHARACTERS: legal because §2023:13.18.43.3 SR3 bounds the description by its maximum (9 + 3 + 8 = 20, D-FRA (iv)).
      *> What the indexed organization adds is the KEY. §2023:9.1.7.4: "For each key, the number of such components, their
      *> length, and their relative positions within the record area are fixed file attributes and shall not be changed
      *> once the physical file has been created." The key KY sits BEHIND the variable member A, so a store that placed
      *> the key where the CURRENT record puts it (after 3 characters in one record, after 1 in the next, after none in
      *> the third) would give the key a different position in every record. D-FRA (vi) (docs/CONFORMANCE.md) puts each
      *> member at the position it has at its maximum size - KY at byte 10 of 20 in every record - so the key window is
      *> the same in all of them, and a record is found, ordered and replaced by the key the program wrote.
      *>   W1 W2 W3  KB1, KA2, KC3 written in that order: '00' each (A holds 3, 1 and 0 characters).
      *>   W4        KA2 again: the prime record key is unique (§2023:14.9.51.4 GR42b; §2023:9.1.7.4: "shall be unique"), the invalid key condition
      *>             '22', INVALID KEY runs.
      *>   RK1 RK3   random READ of KB1 and KC3 with junk in the members: every member comes back.
      *>   ST N1-N3  START KEY EQUAL KA2 then READ NEXT three times: the records come back in ASCENDING KEY order
      *>             (§2023:9.1.8.2: "ascending based on the value of the key of reference"), KA2, KB1, KC3, not in the order
      *>             written; after KC3 the file is exhausted (N4 '10').
      *>   RW RK1B   REWRITE of KB1 with other member lengths; READ shows the new members and the same key.
      *>   DL RK2B   DELETE of KA2, then a READ of KA2: '23'; START KEY GREATER than KC3: '23'.
      *> WHY EACH LEG CAN FAIL: the members are overwritten with junk before each READ, so a value that is right can only
      *> have come from the file; a key window that moved with the record's lengths would answer '23' for KC3 (whose A is
      *> empty) and order the records by the wrong bytes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1880FI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb1880fi.dat" ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC RECORD KEY IS KY
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD CONTAINS 20 CHARACTERS.
       01  R.
           05 A  PIC X DYNAMIC LENGTH LIMIT 9.
           05 KY PIC X(3).
           05 C  PIC X DYNAMIC LENGTH LIMIT 8.
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           MOVE "AAA" TO A.
           MOVE "KB1" TO KY.
           MOVE "CCCC" TO C.
           WRITE R.
           DISPLAY "W1 " FS.
           MOVE "B" TO A.
           MOVE "KA2" TO KY.
           MOVE "DDDDDD" TO C.
           WRITE R.
           DISPLAY "W2 " FS.
           MOVE "" TO A.
           MOVE "KC3" TO KY.
           MOVE "" TO C.
           WRITE R.
           DISPLAY "W3 " FS.
           MOVE "XXXXXXXXX" TO A.
           MOVE "KA2" TO KY.
           MOVE "Z" TO C.
           WRITE R INVALID KEY DISPLAY "W4 IK" NOT INVALID KEY DISPLAY "W4 NIK" END-WRITE.
           DISPLAY "W4 " FS.
           CLOSE F.
           OPEN I-O F.
           MOVE "ZZZZZZZZ" TO A.
           MOVE "KB1" TO KY.
           MOVE "Y" TO C.
           READ F.
           DISPLAY "RK1 A=[" A "] KY=[" KY "] C=[" C "] " FS.
           MOVE "ZZZZZZZZ" TO A.
           MOVE "KC3" TO KY.
           MOVE "Y" TO C.
           READ F.
           DISPLAY "RK3 A=[" A "] KY=[" KY "] C=[" C "] " FS.
           MOVE "KA2" TO KY.
           START F KEY IS EQUAL TO KY.
           DISPLAY "ST " FS.
           MOVE "ZZZZZZZZ" TO A.
           MOVE "???" TO KY.
           MOVE "Y" TO C.
           READ F NEXT.
           DISPLAY "N1 A=[" A "] KY=[" KY "] C=[" C "] " FS.
           READ F NEXT.
           DISPLAY "N2 A=[" A "] KY=[" KY "] C=[" C "] " FS.
           READ F NEXT.
           DISPLAY "N3 A=[" A "] KY=[" KY "] C=[" C "] " FS.
           READ F NEXT AT END DISPLAY "N4 AT END" NOT AT END DISPLAY "N4 NAE" END-READ.
           DISPLAY "N4 " FS.
           MOVE "KB1" TO KY.
           READ F.
           MOVE "Q" TO A.
           MOVE "EEEEEEEE" TO C.
           REWRITE R.
           DISPLAY "RW " FS.
           MOVE "ZZZZZZZZ" TO A.
           MOVE "KB1" TO KY.
           MOVE "Y" TO C.
           READ F.
           DISPLAY "RK1B A=[" A "] KY=[" KY "] C=[" C "] " FS.
           MOVE "KA2" TO KY.
           DELETE F INVALID KEY DISPLAY "DL IK" END-DELETE.
           DISPLAY "DL " FS.
           READ F INVALID KEY DISPLAY "RK2B IK" NOT INVALID KEY DISPLAY "RK2B NIK" END-READ.
           DISPLAY "RK2B " FS.
           MOVE "KC3" TO KY.
           START F KEY IS GREATER THAN KY INVALID KEY DISPLAY "ST2 IK" END-START.
           DISPLAY "ST2 " FS.
           CLOSE F.
           GOBACK.
END PROGRAM PB1880FI.
*>--- test
*> id: pb1880_variable_group_under_fixed_record_clause_relative
*> rules: [SR-13.18.43.3-3]
*> accept: [2014]
*> portable: unverified
*>---
      *> ISO 1989:2014 §2023:13.18.43 (RECORD clause Format 1) over a VARIABLE-LENGTH GROUP record (§2023:8.5.1.12.1) in a RELATIVE
      *> file: the relative sibling of pb1562_variable_group_under_fixed_record_clause (record sequential). The record holds
      *> two DYNAMIC LENGTH members around a fixed one, in a file described with the fixed-length clause RECORD CONTAINS 20
      *> CHARACTERS. It is LEGAL: §2023:13.18.43.3 SR3 - "No record description entry for the file may specify a number of bytes
      *> greater than integer-1" - bounds the description by its MAXIMUM (§2023:13.18.43.4 GR8b, by D-FRA (iv): a
      *> dynamic-length item counts at its maximum size), and that maximum is its LIMIT (§2023:8.5.1.10.1): 9 + 3 + 8 = 20
      *> bytes, exactly integer-1. A variable-length group "behaves in all respects as though it were in fact contiguous
      *> with its neighbors" (§2023:8.5.1.11.2), so every record is the concatenation of its members as they stand at the WRITE,
      *> and a READ makes that very record available again: each member takes back exactly the characters it was written
      *> with. The physical form is the implementor's (§2023:13.18.43.4 GR2); docs/CONFORMANCE.md D-FRA (vi) fixes it for a
      *> FIXED-length file of ANY organization - each member at the position it has at its maximum size, space padded, read
      *> back without the padding - because a relative record is 20 bytes whatever it holds (GR6).
      *> The relative record number is the record's identity (§2023:9.1.7.3; §2023:14.9.51.4 GR29), and the ARMS below pin what the
      *> record number does and does not change:
      *>   W1 W3 W2  three records written out of order into slots 1, 3 and 2: '00' each.
      *>   R3 R1     random READ of slot 3 then slot 1 with the members overwritten with junk first: every member comes back.
      *>   RW1       REWRITE of slot 1 with other lengths in the same three members: '00', and R1B reads the new members.
      *>   R2        the empty-member record (both variable members empty, the minimum the description describes).
      *> and the exception paths of the same statements, because the fixed form must not hide them:
      *>   W1D       a WRITE of slot 1 again: the invalid key condition (§2023:14.9.51.4 GR33a: the record number names a record that already exists), '22', INVALID KEY runs.
      *>   R4        a READ of slot 4, never written: '23', INVALID KEY runs and NOT INVALID KEY does not.
      *>   D2 R2B    DELETE of slot 2, then READ of slot 2: '23' (the fixed form leaves nothing behind in the slot).
      *> WHY EACH LEG CAN FAIL: the members are overwritten with junk before every READ, so a value that is right can only
      *> have come from the file. Before kb/Work PB1562 the record came back as the 20 characters poured into the first
      *> dynamic member (A=[AAAKEYCCCC       ] KY=[   ] C=[]).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1880FR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb1880fr.dat" ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC RELATIVE KEY IS RK
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD CONTAINS 20 CHARACTERS.
       01  R.
           05 A  PIC X DYNAMIC LENGTH LIMIT 9.
           05 KY PIC X(3).
           05 C  PIC X DYNAMIC LENGTH LIMIT 8.
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  RK PIC 99.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           MOVE "AAA" TO A.
           MOVE "KEY" TO KY.
           MOVE "CCCC" TO C.
           MOVE 1 TO RK.
           WRITE R.
           DISPLAY "W1 " FS.
           MOVE "B" TO A.
           MOVE "K2K" TO KY.
           MOVE "DDDDDD" TO C.
           MOVE 3 TO RK.
           WRITE R.
           DISPLAY "W3 " FS.
           MOVE "" TO A.
           MOVE "K3K" TO KY.
           MOVE "" TO C.
           MOVE 2 TO RK.
           WRITE R.
           DISPLAY "W2 " FS.
           MOVE 1 TO RK.
           WRITE R INVALID KEY DISPLAY "W1D IK" NOT INVALID KEY DISPLAY "W1D NIK" END-WRITE.
           DISPLAY "W1D " FS.
           CLOSE F.
           OPEN I-O F.
           MOVE "ZZZZZZZZ" TO A.
           MOVE "???" TO KY.
           MOVE "Y" TO C.
           MOVE 3 TO RK.
           READ F.
           DISPLAY "R3 A=[" A "] KY=[" KY "] C=[" C "] " FS.
           MOVE "ZZZZZZZZ" TO A.
           MOVE "???" TO KY.
           MOVE "Y" TO C.
           MOVE 1 TO RK.
           READ F.
           DISPLAY "R1 A=[" A "] KY=[" KY "] C=[" C "] " FS.
           MOVE "Q" TO A.
           MOVE "RWR" TO KY.
           MOVE "EEEEEEEE" TO C.
           REWRITE R.
           DISPLAY "RW1 " FS.
           MOVE "ZZZZZZZZ" TO A.
           MOVE "???" TO KY.
           MOVE "Y" TO C.
           MOVE 1 TO RK.
           READ F.
           DISPLAY "R1B A=[" A "] KY=[" KY "] C=[" C "] " FS.
           MOVE "ZZZZZZZZ" TO A.
           MOVE "???" TO KY.
           MOVE "Y" TO C.
           MOVE 2 TO RK.
           READ F.
           DISPLAY "R2 A=[" A "] KY=[" KY "] C=[" C "] " FS.
           MOVE 4 TO RK.
           READ F INVALID KEY DISPLAY "R4 IK" NOT INVALID KEY DISPLAY "R4 NIK" END-READ.
           DISPLAY "R4 " FS.
           MOVE 2 TO RK.
           DELETE F INVALID KEY DISPLAY "D2 IK" END-DELETE.
           DISPLAY "D2 " FS.
           READ F INVALID KEY DISPLAY "R2B IK" NOT INVALID KEY DISPLAY "R2B NIK" END-READ.
           DISPLAY "R2B " FS.
           CLOSE F.
           GOBACK.
END PROGRAM PB1880FR.
