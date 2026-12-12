*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: l1m8_rewrite_format_phrases
*> rules: [FMT-14.7.9.2, FMT-14.9.35.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:14.9.35.2 REWRITE general format — every optional phrase of
      *> the record-name-1 form, alone and combined, in the printed order
      *> Format: REWRITE {record-name-1 | FILE file-name-1} [RECORD]
      *>   [FROM {identifier-1 | literal-1}] [retry-phrase]
      *>   [WITH LOCK | WITH NO LOCK]
      *>   [ |INVALID KEY imperative-1| |NOT INVALID KEY imperative-2| ]
      *>   [END-REWRITE]
      *>   cite.py --check 14.9.35.2 "retry-phrase is described in
      *>     14.7.9" -> OK §2023:14.9.35.2 (General format)
      *> RECORD and WITH are not underlined (optional words); LOCK / NO
      *>   LOCK are one-of-two; the INVALID KEY bracket carries CHOICE
      *>   INDICATORS (§2023:5.2.6.4): either phrase alone, both in EITHER
      *>   order, or neither. RETRY (§2023:14.7.9.2): "arithmetic-expression-1
      *>   TIMES | FOR arithmetic-expression-2 SECONDS | FOREVER", FOR
      *>   optional. The FILE file-name-1 arm (Annex A.4.13) is
      *>   witnessed by pb5579_rewrite_file; this program covers the
      *>   record-name-1 arm.
      *> LOCK MODE IS MANUAL so the LOCK phrases are legal (§2023:14.9.35.3
      *>   SR4 bars them only under automatic locking, OK 4)).
      *> Semantics each leg pins (INDEXED, ACCESS DYNAMIC, keys K1..K5):
      *>   FROM: "equivalent to ... MOVE identifier-1 TO record-name-1
      *>     ... MOVE literal-1 TO record-name-1 ... b) The same REWRITE
      *>     statement without the FROM phrase" (OK §2023:14.9.35.4 GR7).
      *>   Random/dynamic: the record replaced is the one whose prime key
      *>     is in the area; none -> '23' (OK §2023:14.9.35.4 GR23).
      *>   A RETRY phrase acts only after "a file sharing conflict
      *>     condition or a record operation conflict condition" (OK
      *>     §2023:14.7.9.3 GR4); this single connector meets none, so each
      *>     RETRY leg succeeds on its first attempt.
      *>   Branch: INVALID KEY runs on the invalid key condition (OK
      *>     §2023:9.1.14 2)); NOT INVALID KEY on success (OK §2023:9.1.14 2),
      *>     second list). W-BR = "-" means neither ran.
      *>   '00' = successful completion (§2023:9.1.13.2 GR1).
      *> Legs:
      *>   R1 RECORD FROM literal RETRY 3 TIMES WITH NO LOCK, NOT INVALID
      *>      KEY written BEFORE INVALID KEY, END-REWRITE  -> 00 N
      *>   R2 FROM identifier RETRY FOR 2 SECONDS WITH LOCK, INVALID
      *>      KEY then NOT INVALID KEY                     -> 00 N
      *>   R3 RETRY FOREVER NO LOCK (no WITH), both key phrases, key K9
      *>      absent                                        -> 23 I
      *>   R4 LOCK alone (no WITH), no key phrase, no END  -> 00 -
      *>   R5 bare REWRITE record-name                      -> 00 -
      *>   R6 RECORD, NOT INVALID KEY alone                 -> 00 N
      *>   R7 INVALID KEY alone, key K8 absent              -> 23 I
      *> Read-back in key order: K1..K5 as rewritten; no K8/K9 record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1M8RF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "l1m8rf.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS F-KEY
               FILE STATUS IS F-ST
               LOCK MODE IS MANUAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC.
          05 F-KEY PIC XX.
          05 F-DAT PIC X(8).
       WORKING-STORAGE SECTION.
       01 F-ST   PIC XX.
       01 W-BR   PIC X.
       01 W-SRC  PIC X(10) VALUE "K2IDENT-02".
       01 W-EOF  PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE "K1ORIGINAL" TO F-REC. WRITE F-REC.
           MOVE "K2ORIGINAL" TO F-REC. WRITE F-REC.
           MOVE "K3ORIGINAL" TO F-REC. WRITE F-REC.
           MOVE "K4ORIGINAL" TO F-REC. WRITE F-REC.
           MOVE "K5ORIGINAL" TO F-REC. WRITE F-REC.
           CLOSE F.
           OPEN I-O F.
           MOVE "-" TO W-BR.
           REWRITE F-REC RECORD FROM "K1LIT-0001"
               RETRY 3 TIMES
               WITH NO LOCK
               NOT INVALID KEY MOVE "N" TO W-BR
               INVALID KEY MOVE "I" TO W-BR
           END-REWRITE.
           DISPLAY "R1 " F-ST " " W-BR.
           MOVE "-" TO W-BR.
           REWRITE F-REC FROM W-SRC
               RETRY FOR 2 SECONDS
               WITH LOCK
               INVALID KEY MOVE "I" TO W-BR
               NOT INVALID KEY MOVE "N" TO W-BR
           END-REWRITE.
           DISPLAY "R2 " F-ST " " W-BR.
           MOVE "-" TO W-BR.
           MOVE "K9NOSUCH-9" TO F-REC.
           REWRITE F-REC RETRY FOREVER NO LOCK
               INVALID KEY MOVE "I" TO W-BR
               NOT INVALID KEY MOVE "N" TO W-BR
           END-REWRITE.
           DISPLAY "R3 " F-ST " " W-BR.
           MOVE "-" TO W-BR.
           MOVE "K3LOCK-003" TO F-REC.
           REWRITE F-REC LOCK.
           DISPLAY "R4 " F-ST " " W-BR.
           MOVE "K4BARE-004" TO F-REC.
           REWRITE F-REC.
           DISPLAY "R5 " F-ST " " W-BR.
           MOVE "K5NOTIK-05" TO F-REC.
           REWRITE F-REC RECORD
               NOT INVALID KEY MOVE "N" TO W-BR
           END-REWRITE.
           DISPLAY "R6 " F-ST " " W-BR.
           MOVE "-" TO W-BR.
           MOVE "K8NOSUCH-8" TO F-REC.
           REWRITE F-REC
               INVALID KEY MOVE "I" TO W-BR
           END-REWRITE.
           DISPLAY "R7 " F-ST " " W-BR.
           CLOSE F.
           OPEN INPUT F.
           PERFORM UNTIL W-EOF = 1
               READ F NEXT RECORD
                   AT END MOVE 1 TO W-EOF
                   NOT AT END DISPLAY "B=" F-REC
               END-READ
           END-PERFORM.
           CLOSE F.
           DISPLAY "END".
           GOBACK.
END PROGRAM L1M8RF.
*>--- test
*> id: pb1033_integer_operand_full_value
*> rules: [GR-14.7.9.3-1, GR-14.7.9.3-2, GR-14.9.17.4-2, GR-14.9.43.4-4]
*> accept: [2002]
*> portable: unverified
*>---
      *> AN INTEGER OPERAND IS CARRIED AT ITS FULL VALUE (kb/Work PB1033).
      *> An integer data item or literal holds up to 31 digits, and every
      *> consumer below used to narrow it with a C# cast that WRAPS: a value
      *> of 2**32 + 1 = 4294967297 became 1, 2**64 + 3 became 3. Each rule
      *> asks about the VALUE, so each wrapped value took a wrong answer.
      *> - GO TO ... DEPENDING, ISO §2023:14.9.17.4 GR2: control goes to
      *>   procedure-name-1, etc., "depending on the value of identifier-1
      *>   being 1, 2, ..., n"; any other value: "no transfer occurs". So
      *>   G = 4294967297 FALLS THROUGH (the wrap went to P1) and G = 2 goes
      *>   to P2.
      *> - Reference modification, §2023:8.4.3.3.4 GR5c: "a value that
      *>   references a position outside the area of identifier-1" raises
      *>   EC-BOUND-REF-MOD. X is 5 positions: leftmost 4294967297 (the wrap
      *>   read position 1), length 4294967297, and leftmost 2 with length
      *>   2147483647 (its end position 2147483648 overflowed a 32-bit sum
      *>   and passed the test) all raise it; the declarative catches each.
      *> - PERFORM TIMES, §2023:14.9.28.4 GR9: "performed the number of times
      *>   specified by integer-1 or by the value of the data item". A
      *>   20-digit literal (a backend CS1021 before) and C = 2**64 + 1 (the
      *>   wrap performed ONCE) both run past 3 iterations; EXIT PERFORM ends
      *>   each at 3.
      *> - STRING POINTER, §2023:14.9.43.4 GR8: before each move, a pointer that
      *>   "exceeds the number of character positions" of identifier-3 is an
      *>   overflow; GR6: the pointer "is changed ... only by the behavior
      *>   specified above". P = 2**64 + 3 (the wrap wrote at position 3 and
      *>   stored P = 5) takes ON OVERFLOW, leaves OUT1 and P unchanged.
      *> - UNSTRING, §2023:14.9.48.4 GR15a: a pointer "greater than the number
      *>   of character positions" of identifier-1 is an overflow and GR16 a)
      *>   terminates the statement, so Q = 2**64 + 3 is unchanged. GR14: the
      *>   TALLYING item ends at "its value at the beginning of the execution
      *>   ... plus a value equal to the number of data receiving items acted
      *>   upon" — 18446744073709551610 + 1, carried exactly; the pointer
      *>   stops after the first delimiter, at 4 (GR13).
      *> - WRITE ADVANCING 4294967297 LINES and RETRY 4294967297 TIMES / FOR
      *>   4294967297 SECONDS are legal literals that did not COMPILE (CS0221);
      *>   they sit in a branch that never runs, so compiling is the check.
      >>TURN EC-BOUND-REF-MOD CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1033FV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL F ASSIGN TO "pb1033-never-opened.txt".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(3).
       WORKING-STORAGE SECTION.
       01 G    PIC 9(10) VALUE 4294967297.
       01 X    PIC X(5)  VALUE "ABCDE".
       01 S    PIC 9(10) VALUE 4294967297.
       01 L    PIC 9(10) VALUE 2147483647.
       01 C    PIC 9(20) VALUE 18446744073709551617.
       01 N    PIC 9     VALUE 0.
       01 OUT1 PIC X(10) VALUE ALL "-".
       01 P    PIC 9(20) VALUE 18446744073709551619.
       01 Q    PIC 9(20) VALUE 18446744073709551619.
       01 T    PIC 9(20) VALUE 18446744073709551610.
       01 SRC  PIC X(6)  VALUE "AB,CD,".
       01 R1   PIC X(3).
       01 NEVER PIC 9    VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       RM-CHECK SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-REF-MOD.
       RM-CHECK-P.
           DISPLAY "CAUGHT=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           GO TO P1 P2 DEPENDING ON G.
           DISPLAY "GOTO-FELL-THROUGH".
           MOVE 2 TO G.
           GO TO P1 P2 DEPENDING ON G.
           DISPLAY "GOTO-WRONG".
       P1.
           DISPLAY "GOTO-P1-WRONG".
           GOBACK.
       P2.
           DISPLAY "GOTO-P2".
           DISPLAY "START=[" X(S:1) "]".
           DISPLAY "LENGTH=[" X(1:S) "]".
           DISPLAY "END=[" X(2:L) "]".
           PERFORM 99999999999999999999 TIMES
               ADD 1 TO N
               IF N = 3 EXIT PERFORM END-IF
           END-PERFORM.
           DISPLAY "LITERAL-TIMES=" N.
           MOVE 0 TO N.
           PERFORM C TIMES
               ADD 1 TO N
               IF N = 3 EXIT PERFORM END-IF
           END-PERFORM.
           DISPLAY "ITEM-TIMES=" N.
           STRING "AB" DELIMITED BY SIZE INTO OUT1 WITH POINTER P
               ON OVERFLOW DISPLAY "STRING-OVERFLOW"
               NOT ON OVERFLOW DISPLAY "STRING-NO-OVERFLOW"
           END-STRING.
           DISPLAY "OUT1=[" OUT1 "] P=" P.
           UNSTRING SRC DELIMITED BY "," INTO R1 WITH POINTER Q
               ON OVERFLOW DISPLAY "UNSTRING-OVERFLOW"
           END-UNSTRING.
           DISPLAY "Q=" Q.
           MOVE 1 TO Q.
           UNSTRING SRC DELIMITED BY "," INTO R1 WITH POINTER Q
               TALLYING IN T
           END-UNSTRING.
           DISPLAY "R1=[" R1 "] Q=" Q " T=" T.
           IF NEVER = 1
               OPEN INPUT RETRY 4294967297 TIMES F
               OPEN INPUT RETRY FOR 4294967297 SECONDS F
               WRITE R AFTER ADVANCING 4294967297 LINES
           END-IF.
           GOBACK.
END PROGRAM PB1033FV.
*>--- test
*> id: pb3340_retry_forever_own_run_unit_hold
*> rules: [GR-14.7.9.3-3, GR-14.7.9.3-4, GR-14.9.7.4-4]
*> accept: [2023]
*> portable: unverified
*>---
*> kb/Work PB3340 - a RETRY FOREVER phrase does not wait for a hold of its OWN run unit. ISO 14.7.9.3 GR3: "If the FOREVER
*> phrase is specified, the mass storage control system shall attempt to gain access to a locked resource until the
*> input-output operation has been completed." ISO 14.9.7.4 GR4: "For files specified in active APPLY COMMIT clauses that
*> have been closed and not reopened prior to the COMMIT statement, the file locks are released" - so until that COMMIT
*> they stand, and no wait inside the run unit can release them. docs/CONFORMANCE.md DOC-A.1-109 (ISO 9.1.13.8 2), "The
*> implementor shall specify under what conditions a deadlock is detected"): a FOREVER wait on a file held by another
*> connector of this run unit cannot complete, and lands that conflict's own status.
*> F (record sequential) and R (relative), both SHARING WITH NO OTHER under APPLY COMMIT, are written and CLOSEd: each
*> keeps its file lock. G and S name the same physical files and no APPLY COMMIT clause: their OPEN RETRY FOREVER answers
*> '61' at once (ISO 9.1.13.9 1)), their DELETE FILE RETRY FOREVER '62' (ISO 9.1.13.9 2)), and after the COMMIT both
*> OPENs answer '00'. A third file, J, written by an OPEN OUTPUT of an existing file under APPLY COMMIT and SHARING WITH
*> ALL OTHER, is held by the run unit's own replaced transaction (docs/rearchitecture/DESIGN-runtime-library.md 2.2.2.8),
*> which refuses K's writable OPEN the same way.
*> A wait for the run unit's own hold never ends: this case then never finishes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3340RF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb3340rf.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH NO OTHER
               FILE STATUS IS FS.
           SELECT G ASSIGN TO "pb3340rf.dat"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL
               SHARING WITH ALL OTHER
               FILE STATUS IS GS.
           SELECT R ASSIGN TO "pb3340rr.dat"
               ORGANIZATION IS RELATIVE
               SHARING WITH NO OTHER
               FILE STATUS IS RS.
           SELECT S ASSIGN TO "pb3340rr.dat"
               ORGANIZATION IS RELATIVE
               LOCK MODE IS MANUAL
               SHARING WITH ALL OTHER
               FILE STATUS IS SS.
           SELECT J ASSIGN TO "pb3340rj.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               FILE STATUS IS JS.
           SELECT K ASSIGN TO "pb3340rj.dat"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL
               SHARING WITH ALL OTHER
               FILE STATUS IS KS.
       I-O-CONTROL.
           APPLY COMMIT ON F R J.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FREC PIC X(2).
       FD G.
       01 GREC PIC X(2).
       FD R.
       01 RREC PIC X(2).
       FD S.
       01 SREC PIC X(2).
       FD J.
       01 JREC PIC X(2).
       FD K.
       01 KREC PIC X(2).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 GS PIC XX.
       01 RS PIC XX.
       01 SS PIC XX.
       01 JS PIC XX.
       01 KS PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           WRITE FREC FROM "F1"
           CLOSE F
           OPEN OUTPUT R
           WRITE RREC FROM "R1"
           CLOSE R
           OPEN OUTPUT J
           WRITE JREC FROM "J1"
           CLOSE J
           COMMIT
           OPEN EXTEND F
           WRITE FREC FROM "F2"
           CLOSE F
           OPEN EXTEND RETRY FOREVER G
           DISPLAY "G OPEN EXTEND RETRY FOREVER " GS
           DELETE FILE G RETRY FOREVER
           DISPLAY "G DELETE FILE RETRY FOREVER " GS
           OPEN EXTEND R
           WRITE RREC FROM "R2"
           CLOSE R
           OPEN I-O RETRY FOREVER S
           DISPLAY "S OPEN I-O RETRY FOREVER " SS
           DELETE FILE S RETRY FOREVER
           DISPLAY "S DELETE FILE RETRY FOREVER " SS
           OPEN OUTPUT J
           WRITE JREC FROM "J2"
           CLOSE J
           OPEN EXTEND RETRY FOREVER K
           DISPLAY "K OPEN EXTEND RETRY FOREVER " KS
           COMMIT
           OPEN EXTEND RETRY FOREVER G
           DISPLAY "G OPEN AFTER COMMIT " GS
           CLOSE G
           OPEN I-O RETRY FOREVER S
           DISPLAY "S OPEN AFTER COMMIT " SS
           CLOSE S
           OPEN EXTEND RETRY FOREVER K
           DISPLAY "K OPEN AFTER COMMIT " KS
           CLOSE K
           GOBACK.
END PROGRAM PB3340RF.
*>--- test
*> id: pb3340_sequential_holding_exception_paths
*> rules: [GR-9.1.18.2-p1, GR-14.9.7.4-3, GR-14.7.9.3-4, GR-9.1.13.8-1, GR-9.1.13.8-2, GR-9.1.16-p4, GR-9.1.16-p7, GR-9.1.16-p9]
*> accept: [2023]
*> portable: unverified
*>---
*> kb/Work PB3340 - the exception paths of a SEQUENTIAL file under an APPLY COMMIT clause, met by three connectors of the
*> SAME run unit that no APPLY COMMIT clause names (G, with a USE declarative and a FILE STATUS item; H, with a FILE STATUS
*> item alone; K, with neither; all LOCK MODE IS MANUAL, so their READs lock nothing), all four on one physical file under
*> SHARING WITH ALL OTHER. F's transaction holds the end of the file and the record it appended (docs/CONFORMANCE.md DOC-A.1-152, the circumstance ISO 9.1.16 lets the implementor specify: "The
*> implementor may specify circumstances other than a locked logical record that result in the return of a locked record
*> status.").
*> - G's WRITE answers '51' (ISO 9.1.13.8 1): "I-O status = 51. The input-output statement is unsuccessful due to an attempt
*>   to access a record that is currently locked by another file connector"), and its USE AFTER STANDARD EXCEPTION
*>   declarative runs first (ISO 9.1.13.1: EC-I-O-RECORD-OPERATION).
*> - RETRY 2 TIMES ends with '51' (ISO 14.7.9.3 4), closing paragraph: "Otherwise, the statement is unsuccessful"); the
*>   holder is this run unit's own transaction, which cannot end while the statement runs, so RETRY FOREVER ends with the
*>   deadlock '52' (ISO 9.1.13.8 2), "The implementor shall specify under what conditions a deadlock is detected";
*>   docs/CONFORMANCE.md DOC-A.1-109).
*> - H's READ of the record F appended answers '51' with no declarative: the FILE STATUS item tells it and execution goes
*>   on; a READ of a record F did not change answers '00'. A READ IGNORING LOCK makes the held record available ('00',
*>   ISO 14.9.30.4 GR12), and H's REWRITE of it answers '51': it is still held.
*> - K's WRITE meets the same holding with no FILE STATUS item and no declarative: the condition is nonfatal, so execution
*>   continues (ISO 14.6.13.1.4: "Execution of the statement continues as specified in the rules for that statement") and
*>   K's record is not written.
*> - H's OPEN OUTPUT answers '61' (ISO 9.1.13.9 1)) and its DELETE FILE '62' (ISO 9.1.13.9 2)).
*> - After the COMMIT nothing holds the file (ISO 14.9.7.4 GR3: it "permanently applies any changes made to the files
*>   specified in all the active APPLY COMMIT clauses and releases all record locks associated with those files", and GR4
*>   releases the file locks of a closed file): G's WRITE answers '00', and the file holds C1, F's X2 and G's G2.
*> Each line can fail on its own: a statement that ignored the holding answers '00' (and the file shows its record), a
*> RETRY that waited on its own run unit never ends, and a declarative that did not run omits its "USE G" line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3340EX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb3340e.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               FILE STATUS IS FS.
           SELECT G ASSIGN TO "pb3340e.dat"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL
               SHARING WITH ALL OTHER
               FILE STATUS IS GS.
           SELECT H ASSIGN TO "pb3340e.dat"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL
               SHARING WITH ALL OTHER
               FILE STATUS IS HS.
           SELECT K ASSIGN TO "pb3340e.dat"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL
               SHARING WITH ALL OTHER.
       I-O-CONTROL.
           APPLY COMMIT ON F.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FREC PIC X(2).
       FD G.
       01 GREC PIC X(2).
       FD H.
       01 HREC PIC X(2).
       FD K.
       01 KREC PIC X(2).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 GS PIC XX.
       01 HS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       G-ERROR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON G.
       G-SHOW.
           DISPLAY "USE G " GS.
       END DECLARATIVES.
       MAIN-LINE SECTION.
       BEGIN.
           OPEN OUTPUT F
           WRITE FREC FROM "C1"
           CLOSE F
           COMMIT
           OPEN EXTEND F
           WRITE FREC FROM "X2"
           DISPLAY "F WRITE " FS
           OPEN EXTEND G
           WRITE GREC FROM "G2"
           DISPLAY "G WRITE " GS
           WRITE GREC FROM "G2" RETRY 2 TIMES
           DISPLAY "G WRITE RETRY 2 TIMES " GS
           WRITE GREC FROM "G2" RETRY FOREVER
           DISPLAY "G WRITE RETRY FOREVER " GS
           CLOSE G
           OPEN EXTEND K
           WRITE KREC FROM "K2"
           DISPLAY "K WRITE CONTINUES"
           CLOSE K
           OPEN INPUT H
           READ H
           DISPLAY "H READ " HS " " HREC
           READ H
           DISPLAY "H READ " HS
           CLOSE H
           OPEN I-O H
           READ H
           READ H IGNORING LOCK
           DISPLAY "H READ IGNORING LOCK " HS " " HREC
           MOVE "H2" TO HREC
           REWRITE HREC
           DISPLAY "H REWRITE " HS
           CLOSE H
           CLOSE F
           OPEN OUTPUT H
           DISPLAY "H OPEN OUTPUT " HS
           DELETE FILE H
           DISPLAY "H DELETE FILE " HS
           COMMIT
           OPEN EXTEND G
           WRITE GREC FROM "G2"
           DISPLAY "G WRITE AFTER COMMIT " GS
           CLOSE G
           OPEN INPUT H
           DISPLAY "H:" WITH NO ADVANCING
           PERFORM UNTIL HS NOT = "00"
               READ H
                   AT END DISPLAY " END"
                   NOT AT END DISPLAY " " HREC WITH NO ADVANCING
               END-READ
           END-PERFORM
           CLOSE H
           GOBACK.
END PROGRAM PB3340EX.
