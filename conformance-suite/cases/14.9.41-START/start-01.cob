      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb870_start_first_last_relative_exceptions
      *> rules: [GR-14.9.41.4-1, GR-14.9.41.4-2, GR-14.9.41.4-5, GR-14.9.41.4-6, GR-14.9.41.4-7, GR-14.9.41.4-11, GR-14.9.41.4-12, GR-9.1.14-2, GR-9.1.14-3, GR-9.1.14-4, GR-9.1.14-L2.1, GR-9.1.13.7-6, GR-9.1.13.7-7, GR-14.9.49.4-6, GR-14.9.49.4-7]
      *> accept: [2002, 2023]
      *> portable: unverified
      *> constructs: [start-first-last-2002]
      *>---
      *> kb/Work PB870 - START FIRST and START LAST on a RELATIVE file,
      *> the ABNORMAL and EXCEPTION arms. The sibling
      *> l1_start_first_last_relative walks the successful positions
      *> and the empty-file '23'; this program walks every way the same
      *> two statements can fail and what control does next.
      *> The rules (each quotation checked with scripts/spec/cite.py):
      *>   14.9.41.4 GR11/GR12 - "If no records exist in the file, the
      *>     invalid key condition exists and the execution of the
      *>     START statement is unsuccessful."
      *>   14.9.41.4 GR1  - "The open mode of the file connector
      *>     referenced by file-name-1 shall be input or I-O."; 9.1.13.7
      *>     7) makes the violation I-O status 47: "The execution of a
      *>     READ or START statement is attempted referencing a file
      *>     connector that is not open in the input or I-O mode."
      *>   14.9.41.4 GR2  - the record area is not altered.
      *>   14.9.41.4 GR5  - "the file position indicator indicates that
      *>     an optional input file is not present, the invalid key
      *>     condition exists"; 9.1.13.5 3) b) gives its status, 23.
      *>   14.9.41.4 GR7  - "Following the unsuccessful execution of a
      *>     START statement, the file position indicator is set to
      *>     indicate that no valid record position has been
      *>     established."; 9.1.13.7 6) a) reads it back as 46 on the
      *>     next sequential READ.
      *>   9.1.14 2) - with an INVALID KEY phrase "any applicable
      *>     exception processing statements are not executed";
      *>   9.1.14 3) - without one they ARE, "If control is returned
      *>     from those statements or there are no applicable exception
      *>     processing statements, control is transferred to the end of
      *>     the input-output statement"; 9.1.14 4) - with neither the
      *>     control goes straight to the end of the statement;
      *>   9.1.14 (the unsuccessful completion that is NOT an invalid
      *>     key condition, item 1 of the second list) - the
      *>     exception processing statements run, the INVALID KEY and
      *>     NOT INVALID KEY phrases do not (47 is not one of the
      *>     9.1.13.5 values).
      *>   14.9.49.4 GR6 a) - a USE procedure naming the file runs
      *>     "unless an AT END or INVALID KEY phrase takes precedence";
      *>     GR7 b) - a non-fatal status returns control to the end of
      *>     the statement.
      *> WHY EACH LEG CAN FAIL. C0 is the control: a READ of the empty
      *> file after OPEN is the at end condition, 10. S3 repeats the READ
      *> after a failed START and must read 46 instead, so an emitter
      *> that does not invalidate the position on a failed START prints
      *> 10 there. S1 must run INVALID KEY and NOT the USE procedure, S2
      *> the reverse; S4 and S5 take neither phrase (47), S4 on a file
      *> open OUTPUT and S5 on a closed one; S6 is the absent OPTIONAL
      *> file; S7 is a file no USE procedure covers, which must simply
      *> continue with the status set.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB870EXC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FE ASSIGN TO "pb870e.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS EK
               FILE STATUS IS ST-E.
           SELECT FW ASSIGN TO "pb870w.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WK
               FILE STATUS IS ST-W.
           SELECT OPTIONAL FO ASSIGN TO "pb870o-absent.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS OK-K
               FILE STATUS IS ST-O.
           SELECT FN ASSIGN TO "pb870n.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS NK
               FILE STATUS IS ST-N.
       DATA DIVISION.
       FILE SECTION.
       FD FE.
       01 E-REC.
          05 E-VAL PIC X(4).
       FD FW.
       01 W-REC PIC X(4).
       FD FO.
       01 O-REC PIC X(4).
       FD FN.
       01 N-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 EK   PIC 9(4).
       01 WK   PIC 9(4).
       01 OK-K PIC 9(4).
       01 NK   PIC 9(4).
       01 ST-E PIC XX.
       01 ST-W PIC XX.
       01 ST-O PIC XX.
       01 ST-N PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DSE SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON FE.
       DSE1.
           DISPLAY "DECL-E " ST-E.
       DSW SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON FW.
       DSW1.
           DISPLAY "DECL-W " ST-W.
       DSO SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON FO.
       DSO1.
           DISPLAY "DECL-O " ST-O.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
      *> Two relative files with no records at all.
           OPEN OUTPUT FE
           CLOSE FE
           OPEN OUTPUT FN
           CLOSE FN
      *> ---- C0, the control: READ after OPEN is at end (10) ------
           OPEN INPUT FE
           READ FE NEXT
               AT END DISPLAY "C0 AT-END " ST-E
               NOT AT END DISPLAY "C0 NAE"
           END-READ
           CLOSE FE
      *> ---- S1: FIRST, INVALID KEY present (GR11, 9.1.14 2) -----
           OPEN INPUT FE
           DISPLAY "OPEN-E " ST-E
           MOVE "KEEP" TO E-VAL
           START FE FIRST
               INVALID KEY DISPLAY "S1 INVALID " ST-E
               NOT INVALID KEY DISPLAY "S1 NOT-INVALID " ST-E
           END-START
           DISPLAY "S1 AREA=" E-VAL
      *> ---- S2: LAST, no phrase: the USE procedure runs (GR12) --
           START FE LAST
           DISPLAY "S2 STATUS " ST-E
      *> ---- S3: the READ after a failed START is 46, not 10 -----
           READ FE NEXT
               AT END DISPLAY "S3 AT-END"
               NOT AT END DISPLAY "S3 NAE"
           END-READ
           DISPLAY "S3 STATUS " ST-E
           CLOSE FE
      *> ---- S4: FIRST on a file open OUTPUT (GR1, 47) ------------
           OPEN OUTPUT FW
           START FW FIRST
               INVALID KEY DISPLAY "S4 INVALID"
               NOT INVALID KEY DISPLAY "S4 NOT-INVALID"
           END-START
           DISPLAY "S4 STATUS " ST-W
           CLOSE FW
      *> ---- S5: LAST on a file that is not open (GR1, 47) -------
           START FW LAST
               INVALID KEY DISPLAY "S5 INVALID"
               NOT INVALID KEY DISPLAY "S5 NOT-INVALID"
           END-START
           DISPLAY "S5 STATUS " ST-W
      *> ---- S6: an absent OPTIONAL input file (GR5, 23) ----------
           OPEN INPUT FO
           DISPLAY "OPEN-O " ST-O
           START FO FIRST
               INVALID KEY DISPLAY "S6 INVALID " ST-O
               NOT INVALID KEY DISPLAY "S6 NOT-INVALID"
           END-START
           START FO LAST
           DISPLAY "S6 STATUS " ST-O
           CLOSE FO
      *> ---- S7: no USE procedure covers the file (9.1.14 4) -----
           OPEN INPUT FN
           START FN FIRST
           DISPLAY "S7 STATUS " ST-N
           CLOSE FN
           GOBACK.
       END PROGRAM PB870EXC.
      *>--- test
      *> id: l1_start_relative_key_item
      *> rules: [GR-14.9.41.4-10]
      *> accept: [2002, 2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.41.4 GR10 — "The comparison described in General
      *> rule 9 uses the data item referenced by the RELATIVE KEY
      *> clause in the file control entry associated with file-name-1."
      *> The file is SPARSE — records at relative record numbers 3, 7
      *> and 9 — so the answer to a comparison is a value the file's
      *> shape cannot supply by accident.
      *>   S1  RK holds 5 and the relation is GREATER. §2023:14.9.41.4 GR9a:
      *>       "the file position indicator is set to the relative
      *>       record number of the first logical record in the file
      *>       whose key satisfies the comparison searching the file
      *>       sequentially" — that is 7. The following READ NEXT makes
      *>       that record available (§2023:14.9.30.4 GR21b) and §2023:14.9.30.4
      *>       GR25 moves its relative record number into the RELATIVE
      *>       KEY item, so K1 prints 0007 and V1 prints R007.
      *>   S2  The KEY phrase OMITTED. §2023:14.9.41.4 GR8: "the START
      *>       statement behaves as though KEY IS EQUAL TO data-name-1
      *>       had been specified, where data-name-1 is the name of the
      *>       key specified in the RELATIVE KEY clause" — so with RK
      *>       holding 7 the position is record 7 again. Both spellings
      *>       of the statement resolve to the SAME data item, which is
      *>       what GR10 asserts.
      *>   S3  RK holds 9 and the relation is GREATER: no record has a
      *>       higher relative record number, so §2023:14.9.41.4 GR9c gives
      *>       the invalid key condition and '23' (§2023:9.1.13.5 — of the
      *>       invalid-key values only '23' can arise from a START;
      *>       '21', '22' and '24' are all WRITE/REWRITE conditions).
      *>       S1 and S3 differ ONLY in the content of RK, so the
      *>       comparison demonstrably reads that item.
      *> R-VAL is overwritten with XXXXXX before each READ, so the
      *> record content printed can only have come from the file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1STR10.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FR ASSIGN TO "l1str10r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK
               FILE STATUS IS ST-R.
       DATA DIVISION.
       FILE SECTION.
       FD FR.
       01 R-REC.
          05 R-VAL PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK   PIC 9(4).
       01 ST-R PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT FR
           MOVE 3 TO RK
           MOVE "R003" TO R-VAL
           WRITE R-REC
           MOVE 7 TO RK
           MOVE "R007" TO R-VAL
           WRITE R-REC
           MOVE 9 TO RK
           MOVE "R009" TO R-VAL
           WRITE R-REC
           CLOSE FR
           OPEN INPUT FR
      *> ---- KEY phrase naming the RELATIVE KEY item -------------
           MOVE "XXXX" TO R-VAL
           MOVE 5 TO RK
           START FR KEY IS > RK
               INVALID KEY DISPLAY "S1INV=YES"
               NOT INVALID KEY DISPLAY "S1INV=NO"
           END-START
           DISPLAY "S1=" ST-R
           READ FR NEXT AT END CONTINUE END-READ
           DISPLAY "K1=" RK " V1=" R-VAL
      *> ---- KEY phrase omitted (GR8 defaults to the same item) --
           MOVE "XXXX" TO R-VAL
           MOVE 7 TO RK
           START FR
               INVALID KEY DISPLAY "S2INV=YES"
               NOT INVALID KEY DISPLAY "S2INV=NO"
           END-START
           DISPLAY "S2=" ST-R
           READ FR NEXT AT END CONTINUE END-READ
           DISPLAY "K2=" RK " V2=" R-VAL
      *> ---- the same relation, a different RELATIVE KEY value ---
           MOVE 9 TO RK
           START FR KEY IS > RK
               INVALID KEY DISPLAY "S3INV=YES"
               NOT INVALID KEY DISPLAY "S3INV=NO"
           END-START
           DISPLAY "S3=" ST-R
           CLOSE FR
           GOBACK.
       END PROGRAM L1STR10.
      *>--- test
      *> id: l1_start_first_last_relative
      *> rules: [GR-14.9.41.4-11, GR-14.9.41.4-12]
      *> accept: [2002, 2023]
      *> portable: unverified
      *> constructs: [start-first-last-2002]
      *>---
      *> ISO §2023:14.9.41.4 GR11 and GR12 (RELATIVE FILES).
      *> GR11 — "If FIRST is specified, the file position indicator is
      *> set to the relative record number of the first existing
      *> logical record in the file. If no records exist in the file,
      *> the invalid key condition exists and the execution of the
      *> START statement is unsuccessful."
      *> GR12 — the same for LAST and "the last existing logical
      *> record".
      *> EDITIONS (kb/Work PB870). FIRST and LAST are ONE construct
      *> (start-first-last-2002; docs/VERSION_CHANGE_REFERENCE.md row
      *> 7.38), gated once for every organization, so GR11 and GR12
      *> exist wherever their INDEXED twins GR18 and GR19 do: the
      *> program is accepted from 2002, with one output at every
      *> edition. Its refusal below 2002 is
      *> pb870-start-first-last-relative-85.
      *> The word the goldens have to bite on is EXISTING. FR is
      *> SPARSE: its records are at relative record numbers 3, 7 and 9,
      *> so "first existing" is 3 (not 1, the lowest number the file
      *> could hold) and "last existing" is 9 (not 3, the count).
      *>   FK  START FIRST, then READ NEXT. §2023:14.9.30.4 GR21b makes the
      *>       record the START selected available and GR25 moves its
      *>       relative record number into the RELATIVE KEY item, so
      *>       the indicator's value prints outright: 0003, with R003.
      *>       RK is deliberately set to 5 beforehand — FIRST takes no
      *>       operand, and a phrase that (wrongly) consulted RK could
      *>       not answer 3.
      *>   LK  START LAST, then READ NEXT: 0009 with R009. RK holds
      *>       0003 at that point, so again the answer cannot have come
      *>       from the key item.
      *>   EF/EL  A relative file with no records at all. Both phrases
      *>       take the INVALID KEY imperative and set '23': §2023:9.1.13.5
      *>       lists the invalid-key values, and '21', '22' and '24'
      *>       are all WRITE or REWRITE conditions, so '23' is the only
      *>       one a START can produce — the value the standard states
      *>       outright in the indexed and sequential twins of these
      *>       rules (GR18, GR19, GR20, GR21).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1STRFL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FR ASSIGN TO "l1strflr.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK
               FILE STATUS IS ST-R.
           SELECT FE ASSIGN TO "l1strfle.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS EK
               FILE STATUS IS ST-E.
       DATA DIVISION.
       FILE SECTION.
       FD FR.
       01 R-REC.
          05 R-VAL PIC X(4).
       FD FE.
       01 E-REC.
          05 E-VAL PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK   PIC 9(4).
       01 EK   PIC 9(4).
       01 ST-R PIC XX.
       01 ST-E PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT FR
           MOVE 3 TO RK
           MOVE "R003" TO R-VAL
           WRITE R-REC
           MOVE 7 TO RK
           MOVE "R007" TO R-VAL
           WRITE R-REC
           MOVE 9 TO RK
           MOVE "R009" TO R-VAL
           WRITE R-REC
           CLOSE FR
      *> A relative file with no records at all.
           OPEN OUTPUT FE
           CLOSE FE
      *> ---- FIRST on a sparse file (GR11) -----------------------
           OPEN INPUT FR
           MOVE 5 TO RK
           MOVE "XXXX" TO R-VAL
           START FR FIRST
               INVALID KEY DISPLAY "F1INV=YES"
               NOT INVALID KEY DISPLAY "F1INV=NO"
           END-START
           DISPLAY "F1=" ST-R
           READ FR NEXT AT END CONTINUE END-READ
           DISPLAY "FK=" RK " FV=" R-VAL
      *> ---- LAST on a sparse file (GR12) ------------------------
           MOVE "XXXX" TO R-VAL
           START FR LAST
               INVALID KEY DISPLAY "L1INV=YES"
               NOT INVALID KEY DISPLAY "L1INV=NO"
           END-START
           DISPLAY "L1=" ST-R
           READ FR NEXT AT END CONTINUE END-READ
           DISPLAY "LK=" RK " LV=" R-VAL
           CLOSE FR
      *> ---- both phrases on a file with no records --------------
           OPEN INPUT FE
           DISPLAY "EOPEN=" ST-E
           START FE FIRST
               INVALID KEY DISPLAY "EFINV=YES"
               NOT INVALID KEY DISPLAY "EFINV=NO"
           END-START
           DISPLAY "EF=" ST-E
           START FE LAST
               INVALID KEY DISPLAY "ELINV=YES"
               NOT INVALID KEY DISPLAY "ELINV=NO"
           END-START
           DISPLAY "EL=" ST-E
           CLOSE FE
           GOBACK.
       END PROGRAM L1STRFL.
      *>--- test
      *> id: pb870_start_first_last_relative_ecio_checked
      *> rules: [GR-14.9.41.4-11, GR-14.9.41.4-12, GR-9.1.14-1, GR-9.1.14-2, GR-9.1.14-3, GR-9.1.13.7-7]
      *> accept: [2002, 2023]
      *> portable: unverified
      *> constructs: [start-first-last-2002]
      *>---
      *> kb/Work PB870 - START FIRST and START LAST on a RELATIVE file
      *> with EC-I-O CHECKING ENABLED. The sibling
      *> pb870_start_first_last_relative_exceptions leaves checking off;
      *> this program is the checked arm of the same two statements
      *> (campaign PB3353: EC-I-O conditions with and without USE
      *> declaratives and FILE STATUS).
      *> The rules (each quotation checked with scripts/spec/cite.py):
      *>   14.9.41.4 GR11/GR12 - the empty file makes the invalid key
      *>     condition exist; 9.1.14 1) - "if enabled, the
      *>     EC-I-O-INVALID-KEY exception condition is set to exist",
      *>     so it is the last exception status (15.33.3).
      *>   9.1.14 2) - with an INVALID KEY phrase the phrase runs and
      *>     "any applicable exception processing statements are not
      *>     executed" (legs K1, K3A).
      *>   9.1.14 3) / 14.6.13.1.4 3) - without the phrase the
      *>     applicable USE procedure runs, and "If execution of the
      *>     declarative completes normally, execution continues as
      *>     specified in the rules for normal execution", i.e. the
      *>     statement ends (legs K2, K3B), with or without a FILE
      *>     STATUS clause (FE has none, FG has one).
      *>   9.1.13.7 7) - START on a connector not open input or I-O is
      *>     I-O status 47, a fatal EC-I-O-LOGIC-ERROR, which is NOT
      *>     the invalid key condition: the USE declarative below names
      *>     only EC-I-O-INVALID-KEY and does not apply, so 14.6.13.1.3
      *>     7) "If checking for the exception condition is enabled,
      *>     execution of the run unit is terminated abnormally" even
      *>     though FG has a FILE STATUS clause (DOC-A.1-103). The
      *>     golden's output therefore stops after "K4 BEFORE".
      *> WHY EACH LEG CAN FAIL. A START that stopped raising the
      *> condition under checking prints blanks or another name in K1,
      *> K2, K3; one that ran the USE procedure for K1 or K3A prints an
      *> extra DECL line; one that continued past the 47 prints K4
      *> AFTER.
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB870ECK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FE ASSIGN TO "pb870ck-e.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS EK.
           SELECT FG ASSIGN TO "pb870ck-g.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS GK
               FILE STATUS IS ST-G.
       DATA DIVISION.
       FILE SECTION.
       FD FE.
       01 E-REC PIC X(4).
       FD FG.
       01 G-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 EK   PIC 9(4).
       01 GK   PIC 9(4).
       01 ST-G PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-INVALID-KEY.
       D11.
           DISPLAY "DECL [" FUNCTION EXCEPTION-STATUS "]".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT FE
           CLOSE FE
           OPEN OUTPUT FG
           CLOSE FG
           OPEN INPUT FE
           OPEN INPUT FG
      *> ---- K1: FE (no FILE STATUS), INVALID KEY phrase ---------
           START FE FIRST
               INVALID KEY DISPLAY "K1 INVALID ["
                   FUNCTION EXCEPTION-STATUS "]"
               NOT INVALID KEY DISPLAY "K1 NOT-INVALID"
           END-START
      *> ---- K2: FE, no phrase: the USE procedure runs -----------
           START FE LAST
           DISPLAY "K2 AFTER"
      *> ---- K3: FG (with FILE STATUS) both ways -----------------
           START FG FIRST
               INVALID KEY DISPLAY "K3A INVALID " ST-G " ["
                   FUNCTION EXCEPTION-STATUS "]"
           END-START
           START FG LAST
           DISPLAY "K3B AFTER " ST-G
           CLOSE FE
           CLOSE FG
      *> ---- K4: START on the closed FG: fatal 47, run unit ends -
           DISPLAY "K4 BEFORE"
           START FG LAST
           DISPLAY "K4 AFTER " ST-G
           GOBACK.
       END PROGRAM PB870ECK.
      *>--- test
      *> id: pb870_start_first_last_relative_nofs_nouse
      *> rules: [GR-14.9.41.4-11, GR-14.9.41.4-12, GR-9.1.14-2, GR-9.1.14-4, GR-9.1.13.7-7]
      *> accept: [2002, 2023]
      *> portable: unverified
      *> constructs: [start-first-last-2002]
      *>---
      *> kb/Work PB870 - START FIRST and START LAST on a RELATIVE file
      *> that has NO FILE STATUS clause and NO USE procedure, EC-I-O
      *> checking off (the default). The sibling
      *> pb870_start_first_last_relative_exceptions gives every file a
      *> FILE STATUS clause; this is the arm with nothing to see the
      *> failure (campaign PB3353).
      *> The rules (each quotation checked with scripts/spec/cite.py):
      *>   14.9.41.4 GR11/GR12 - the empty file makes the invalid key
      *>     condition exist (I-O status 23, nonfatal).
      *>   9.1.14 2) - with an INVALID KEY phrase it runs (leg U1).
      *>   9.1.14 4) - with neither phrase "control is transferred to
      *>     the end of the input-output statement": leg U2 continues,
      *>     and a NOT INVALID KEY phrase alone is not executed (U3).
      *>   9.1.13.7 7) - START on a closed file is I-O status 47, a
      *>     fatal status (9.1.13.1: first digit 4). With no FILE
      *>     STATUS clause and no USE procedure, nothing in the
      *>     program can see it; 9.1.13.1 leaves the action to the
      *>     implementor ("If the implementor chooses to continue
      *>     execution of the run unit ...") and this implementation
      *>     terminates the run unit abnormally (docs/CONFORMANCE.md
      *>     DOC-A.1-103; GnuCOBOL does the same). The output stops
      *>     after "U4 BEFORE".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB870NFS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FN ASSIGN TO "pb870nf-n.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS NK.
       DATA DIVISION.
       FILE SECTION.
       FD FN.
       01 N-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 NK PIC 9(4).
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT FN
           CLOSE FN
           OPEN INPUT FN
      *> ---- U1: INVALID KEY phrase runs -------------------------
           START FN FIRST
               INVALID KEY DISPLAY "U1 INVALID"
               NOT INVALID KEY DISPLAY "U1 NOT-INVALID"
           END-START
      *> ---- U2: no phrase, no FILE STATUS, no USE: continues ----
           START FN LAST
           DISPLAY "U2 AFTER"
      *> ---- U3: NOT INVALID KEY alone is not executed -----------
           START FN FIRST
               NOT INVALID KEY DISPLAY "U3 NOT-INVALID"
           END-START
           DISPLAY "U3 AFTER"
           CLOSE FN
      *> ---- U4: START on the closed file: fatal 47, nothing sees it
           DISPLAY "U4 BEFORE"
           START FN LAST
           DISPLAY "U4 AFTER"
           GOBACK.
       END PROGRAM PB870NFS.
      *>--- test
      *> id: pb355_start_length_national_past_operand
      *> rules: [GR-14.9.41.4-13, GR-14.9.41.4-17]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> !! THE SAME RULE ON A NATIONAL KEY, WHERE THE INVENTED PAD IS
      *> NOT EVEN A CHARACTER (kb/Work PB355). ISO 1989:2023
      *> 14.9.41.4 GR17 a): "The specified key is set up by moving the
      *> relevant parts of the record area into a temporary data area."
      *> GR13 fixes the LENGTH unit: "if data-name-1 or
      *> record-key-name-1 is of class national, arithmetic-expression-1
      *> is the number of national character positions" - so LENGTH 2
      *> is TWO NATIONAL POSITIONS, four bytes of the eight-byte key.
      *> GN-PFX is ONE national position (14.9.41.3 SR6 b): leftmost-
      *> coincident with the prime key, same class, category and usage,
      *> and shorter), so a LENGTH of 2 counts one position PAST it and
      *> the missing position has to come from the RECORD AREA.
      *> Taking data-name-1's own two bytes and padding to four with
      *> the alphanumeric space manufactures 0x20 0x20 where a national
      *> position is a UTF-16BE PAIR - 14.9.30.4 GR15 says a trailing
      *> national space is "the national space character", two bytes -
      *> so the padded reading does not merely search for the wrong
      *> value, it searches for a value no record area can hold.
      *>
      *> THE FILE (ascending prime keys, 14.9.51):
      *>   N"AAAA" ONE  /  N"ABBB" TWO  /  N"ACCC" THREE
      *> First two positions of each key: AA, AB, AC.
      *> 14.9.30.4 GR21 b) makes the START-selected record the one the
      *> following READ NEXT delivers; 9.1.13.2 rule 1 gives '00'.
      *>
      *> DERIVATION:
      *>  N1  MOVE N"AB" to the 4-position key space-fills the area to
      *>      N"AB  ". LENGTH 2 -> the temporary area is the key's first
      *>      TWO positions IN THE AREA, N"AB"; each record's key is cut
      *>      to two positions (AA / AB / AC) and EQUAL stops on ABBB
      *>                                                    -> TWO.
      *>      From GN-PFX alone: 00 41 padded with 20 20, which equals
      *>      none of 00 41 00 41 / 00 41 00 42 / 00 41 00 43: '23'.
      *>  N2  the same area, operator GREATER: the first key whose two
      *>      positions exceed N"AB" is ACCC          -> THREE.
      *>      From GN-PFX: 00 41 20 20 exceeds all three (0x20 > 0x00
      *>      at the third byte), so nothing is greater: '23'.
      *>  N3  the complement - LENGTH 1 is no longer than GN-PFX, both
      *>      readings give N"A", and every key starts with it, so the
      *>      FIRST record answers                     -> ONE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB355SLN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "pb355sln.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-PRIME
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 IX-PRIME PIC N(4).
          05 IX-DATA  PIC X(6).
       01 IX-VIEW.
          05 GN-PFX   PIC N(1).
          05 GN-REST  PIC N(3).
          05 GN-TAIL  PIC X(6).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT IXF
           MOVE N"AAAA" TO IX-PRIME
           MOVE "ONE   " TO IX-DATA
           WRITE IX-REC
           MOVE N"ABBB" TO IX-PRIME
           MOVE "TWO   " TO IX-DATA
           WRITE IX-REC
           MOVE N"ACCC" TO IX-PRIME
           MOVE "THREE " TO IX-DATA
           WRITE IX-REC
           CLOSE IXF
           OPEN INPUT IXF
      *> N1 - LENGTH 2 reaches one national position past GN-PFX.
           MOVE N"AB" TO IX-PRIME
           START IXF KEY IS = GN-PFX WITH LENGTH 2
               INVALID KEY DISPLAY "N1=INVALID"
           END-START
           DISPLAY "N1-ST=" ST
           READ IXF NEXT AT END DISPLAY "N1=EOF" END-READ
           DISPLAY "N1=" IX-DATA
      *> N2 - the same reach under GREATER.
           MOVE N"AB" TO IX-PRIME
           START IXF KEY IS > GN-PFX WITH LENGTH 2
               INVALID KEY DISPLAY "N2=INVALID"
           END-START
           DISPLAY "N2-ST=" ST
           READ IXF NEXT AT END DISPLAY "N2=EOF" END-READ
           DISPLAY "N2=" IX-DATA
      *> N3 - the complement: a LENGTH no longer than the operand.
           MOVE N"AB" TO IX-PRIME
           START IXF KEY IS >= GN-PFX WITH LENGTH 1
               INVALID KEY DISPLAY "N3=INVALID"
           END-START
           DISPLAY "N3-ST=" ST
           READ IXF NEXT AT END DISPLAY "N3=EOF" END-READ
           DISPLAY "N3=" IX-DATA
           CLOSE IXF
           GOBACK.
       END PROGRAM PB355SLN.
      *>--- test
      *> id: pb355_start_length_past_operand
      *> rules: [GR-14.9.41.4-13, GR-14.9.41.4-17]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> !! START'S TEMPORARY KEY AREA IS CUT OUT OF THE RECORD AREA
      *> (kb/Work PB355). ISO 1989:2023 14.9.41.4 GR17 a): "The
      *> specified key is set up by moving the relevant parts of the
      *> record area into a temporary data area." b): "The length of
      *> this temporary area is considered to be the length specified
      *> in the LENGTH clause, if specified, or else the length of
      *> record-key-name-1, if specified, or else the length of
      *> data-name-1."  GR16 says which key a) means: "The key
      *> specified in the KEY phrase, or that shares a leftmost
      *> character with the data item specified in the KEY phrase,
      *> becomes the key of reference."
      *> So the search key is THE KEY OF REFERENCE'S CHARACTERS IN THE
      *> RECORD AREA, cut to the b) length - data-name-1 names the key
      *> and supplies a default length, and is never itself the source.
      *> The two readings coincide for every length no longer than
      *> data-name-1 (a generic key's own content IS the area's content
      *> at those positions - 13.18.33.4 GR3: "Multiple level 1 entries
      *> subordinate to a FD or SD entry represent implicit
      *> redefinitions of the same area"), so only a LENGTH counting
      *> PAST the operand can tell them apart. A1-A4 do; A5-A6 are the
      *> complement, pinning that the short case did not move.
      *>
      *> THE FILE (written in ascending prime-key order, 14.9.51):
      *>   prime  alt    data        prime order   alternate order
      *>   AB01   ZZ01   REC-01      AB01 AB99 CD01   YY01 ZZ01 ZZ99
      *>   AB99   ZZ99   REC-99
      *>   CD01   YY01   REC-CD
      *> GN-PFX (X(2) at the prime key's leftmost position) and GN-APFX
      *> (X(2) at the alternate key's) are 14.9.41.3 SR6 b) generic
      *> keys: same class, category and usage, and shorter.
      *> 14.9.30.4 GR21 b) makes the START-selected record the one the
      *> following READ NEXT delivers; 9.1.13.2 rule 1 gives '00'.
      *>
      *> DERIVATION, arm by arm - every value below is computed from
      *> the rules above, none from the compiler:
      *>  A1  area prime = "AB01", LENGTH 4 -> temp "AB01"; keys cut to
      *>      4 are AB01/AB99/CD01; EQUAL stops on AB01     -> REC-01.
      *>      Building the temp from GN-PFX instead gives "AB" padded
      *>      to "AB  ", which equals no key at all: '23'.
      *>  A2  area prime = "AB99", LENGTH 3 -> temp "AB9"; keys cut to
      *>      3 are AB0/AB9/CD0; EQUAL stops on AB99        -> REC-99.
      *>      From GN-PFX: "AB " - again no match, '23'.
      *>  A3  area prime = "AB50", LENGTH 4, operator GREATER -> temp
      *>      "AB50"; the first key cut to 4 that exceeds it is AB99
      *>                                                   -> REC-99.
      *>      From GN-PFX: "AB  ", and "AB01" > "AB  " is TRUE, so the
      *>      padded reading answers REC-01 - a WRONG RECORD, silently.
      *>  A4  the ALTERNATE key of reference: area alt = "YY01",
      *>      LENGTH 4 -> temp "YY01"; the alternate keys cut to 4 are
      *>      YY01/ZZ01/ZZ99 and EQUAL stops on YY01, whose record is
      *>      the CD01 one                                 -> REC-CD.
      *>      From GN-APFX: "YY  ", no match, '23'.
      *>  A5  the complement - LENGTH 2, no longer than GN-PFX, so both
      *>      readings give "AB" out of the area's "ABZZ"; keys cut to
      *>      2 are AB/AB/CD and NOT LESS stops on AB01     -> REC-01.
      *>      (Had the LENGTH been ignored, "AB01" >= "ABZZ" is false
      *>      and the answer would be REC-CD, so the arm also pins that
      *>      the count is honoured.)
      *>  A6  no LENGTH phrase: GR17 b)'s "else the length of
      *>      data-name-1" makes the temp TWO characters, "AB" out of
      *>      the same "ABZZ", and EQUAL stops on AB01      -> REC-01.
      *>      (Defaulting to the KEY's length 4 would compare "ABZZ"
      *>      and find nothing: '23'.)
      *>  A7  GR14 - "If arithmetic-expression-1 does not evaluate to a
      *>      positive nonzero integer that is less than or equal to
      *>      the length of the associated key, the I-O status value
      *>      ... is set to '23', the invalid key condition exists":
      *>      LENGTH 5 exceeds the four-character prime key.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB355SLP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "pb355slp.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-PRIME
               ALTERNATE RECORD KEY IS IX-ALT
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 IX-PRIME PIC X(4).
          05 IX-ALT   PIC X(4).
          05 IX-DATA  PIC X(6).
       01 IX-VIEW.
          05 GN-PFX   PIC X(2).
          05 GN-MID   PIC X(2).
          05 GN-APFX  PIC X(2).
          05 GN-REST  PIC X(8).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT IXF
           MOVE "AB01" TO IX-PRIME
           MOVE "ZZ01" TO IX-ALT
           MOVE "REC-01" TO IX-DATA
           WRITE IX-REC
           MOVE "AB99" TO IX-PRIME
           MOVE "ZZ99" TO IX-ALT
           MOVE "REC-99" TO IX-DATA
           WRITE IX-REC
           MOVE "CD01" TO IX-PRIME
           MOVE "YY01" TO IX-ALT
           MOVE "REC-CD" TO IX-DATA
           WRITE IX-REC
           CLOSE IXF
           OPEN INPUT IXF
      *> A1 - LENGTH 4 reaches two characters past the two-character
      *> generic key, into the rest of the prime key in the area.
           MOVE "AB01" TO IX-PRIME
           START IXF KEY IS = GN-PFX WITH LENGTH 4
               INVALID KEY DISPLAY "A1=INVALID"
           END-START
           DISPLAY "A1-ST=" ST
           READ IXF NEXT AT END DISPLAY "A1=EOF" END-READ
           DISPLAY "A1=" IX-DATA
      *> A2 - the same reach with an ODD length, one past the operand.
           MOVE "AB99" TO IX-PRIME
           START IXF KEY IS = GN-PFX WITH LENGTH 3
               INVALID KEY DISPLAY "A2=INVALID"
           END-START
           DISPLAY "A2-ST=" ST
           READ IXF NEXT AT END DISPLAY "A2=EOF" END-READ
           DISPLAY "A2=" IX-DATA
      *> A3 - GREATER, where the invented spaces answer a DIFFERENT
      *> record instead of failing: the arm that makes this a
      *> wrong-answer defect and not merely a missed positioning.
           MOVE "AB50" TO IX-PRIME
           START IXF KEY IS > GN-PFX WITH LENGTH 4
               INVALID KEY DISPLAY "A3=INVALID"
           END-START
           DISPLAY "A3-ST=" ST
           READ IXF NEXT AT END DISPLAY "A3=EOF" END-READ
           DISPLAY "A3=" IX-DATA
      *> A4 - the same rule on the ALTERNATE key of reference (GR16's
      *> "shares a leftmost character" arm over ALTERNATE RECORD KEY).
           MOVE "YY01" TO IX-ALT
           START IXF KEY IS = GN-APFX WITH LENGTH 4
               INVALID KEY DISPLAY "A4=INVALID"
           END-START
           DISPLAY "A4-ST=" ST
           READ IXF NEXT AT END DISPLAY "A4=EOF" END-READ
           DISPLAY "A4=" IX-DATA
      *> A5 - the complement: a LENGTH no longer than the operand, on
      *> which both readings agree and nothing may move.
           MOVE "AB" TO GN-PFX
           MOVE "ZZ" TO GN-MID
           START IXF KEY IS >= GN-PFX WITH LENGTH 2
               INVALID KEY DISPLAY "A5=INVALID"
           END-START
           DISPLAY "A5-ST=" ST
           READ IXF NEXT AT END DISPLAY "A5=EOF" END-READ
           DISPLAY "A5=" IX-DATA
      *> A6 - no LENGTH phrase: GR17 b) falls back to data-name-1's own
      *> length, NOT to the key's.
           MOVE "AB" TO GN-PFX
           MOVE "ZZ" TO GN-MID
           START IXF KEY IS = GN-PFX
               INVALID KEY DISPLAY "A6=INVALID"
           END-START
           DISPLAY "A6-ST=" ST
           READ IXF NEXT AT END DISPLAY "A6=EOF" END-READ
           DISPLAY "A6=" IX-DATA
      *> A7 - GR14 still bounds the count by the key's own length.
           MOVE "AB" TO GN-PFX
           START IXF KEY IS = GN-PFX WITH LENGTH 5
               INVALID KEY DISPLAY "A7=INVALID"
               NOT INVALID KEY DISPLAY "A7=ACCEPTED"
           END-START
           DISPLAY "A7-ST=" ST
           CLOSE IXF
           GOBACK.
       END PROGRAM PB355SLP.
      *>--- test
      *> id: pb358_start_no_key_phrase
      *> rules: [GR-14.9.41.4-15, GR-14.9.41.4-16, GR-14.9.41.4-17, 1985-GR-IX.4.7.4-2, 1985-GR-IX.4.7.4-4, 1985-GR-IX.4.7.4-10, 1985-GR-IX.4.7.4-11, 1985-GR-IX.4.7.4-12]
      *> accept: [85]
      *>---
      *> ISO 1989:2023 §2023:14.9.41.4 GR15 — "If the KEY phrase is not
      *> specified, the behavior is the same as if KEY IS EQUAL TO
      *> data-name-1 or record-key-name-1 had been specified, with
      *> data-name-1 or record-key-name-1 being the prime record key
      *> for the file." (cite.py --check 14.9.41.4 → OK, §2023:14.9.41.4 GR15
      *>
      *> THE RULE NAMES TWO SPELLINGS OF THE PRIME KEY.
      *> record-key-name-1 is declared by the SOURCE phrase of the
      *> RECORD KEY clause (§2023:12.4.5.12.2), a post-1985 form, so at
      *> COBOL-85 this golden covers the data-name-1 spelling; the
      *> record-key-name-1 spelling is the suite test
      *> pb1099_record_key_source's line F1.
      *> kb/Work PB358, PB1099.
      *>
      *> ⛔ THE DISCRIMINATOR IS L2, NOT L1. "EQUAL TO" is a stronger
      *> claim than "positions somewhere sensible": an implementation
      *> that implied ">=" for the omitted KEY phrase would pass L1
      *> unchanged, because the record whose key EQUALS the operand is
      *> also the first record whose key is >= it. L2 gives the prime
      *> key a value BETWEEN two records ("AB99", strictly after AB02
      *> and strictly before CD03, §2023:8.8.4.2.7 alphanumeric comparison
      *> over the native sequence). Under the implied EQUAL no record
      *> satisfies the comparison, so §2023:14.9.41.4 GR17e 2 — "If the
      *> comparison is not satisfied by any record in the file, the
      *> invalid key condition exists and the execution of the START
      *> statement is unsuccessful" — applies and the INVALID KEY
      *> imperative runs. Under an implied ">=" the START would
      *> SUCCEED and position at CD03. The two readings differ here
      *> and nowhere in L1.
      *> THE STATUS VALUE IS '23', derived not assumed: §2023:9.1.13.5
      *> lists the whole invalid-key family, and '21' (an indexed
      *> WRITE/REWRITE sequence error), '22' (a duplicate key created
      *> by a WRITE or REWRITE) and '24' (a WRITE outside the file's
      *> boundaries) cannot arise from a START, so '23' is the only
      *> applicable value and §2023:9.1.13.1's "if more than one value
      *> applies" tie-break is never reached.
      *>
      *> L3 IS THE COMPLEMENT: the SAME file and the SAME operand
      *> value under an EXPLICIT `KEY IS >=` succeeds and positions at
      *> CD03. Without it, L2's '23' could be read as the file, the
      *> operand or the START verb being broken rather than as the
      *> implied relation being EQUAL.
      *>
      *> L1N ALSO PINS §2023:14.9.41.4 GR16's second sentence — "If the
      *> execution of the START statement is successful, this key of
      *> reference is used for subsequent sequential READ statements
      *> referencing file-name-1" — for the OMITTED-KEY-phrase case:
      *> GR15 makes the prime record key the key of reference, so the
      *> READ NEXT after the one that delivered AB02 walks in PRIME
      *> order and delivers CD03. The records are written AB01, CD03,
      *> AB02 — deliberately NOT in key order — so a walk that merely
      *> followed insertion order would answer AB02 for L1K and AB01
      *> for L1N.
      *>
      *> EDITION: --std 85. GR15 and GR16 carry no edition marker and
      *> Annex E lists no §2023:14.9.41 change, so the data-name-1 spelling
      *> is live at 85/2002/2014/2023; the oldest edition is where a
      *> mis-gated construct would show first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB358STK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "pb358stk.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY
               FILE STATUS IS ST-IX.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 IX-KEY PIC X(4).
          05 IX-VAL PIC X(2).
       WORKING-STORAGE SECTION.
       01 ST-IX PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT IXF
           MOVE "AB01" TO IX-KEY
           MOVE "V1" TO IX-VAL
           WRITE IX-REC INVALID KEY CONTINUE END-WRITE
           MOVE "CD03" TO IX-KEY
           MOVE "V3" TO IX-VAL
           WRITE IX-REC INVALID KEY CONTINUE END-WRITE
           MOVE "AB02" TO IX-KEY
           MOVE "V2" TO IX-VAL
           WRITE IX-REC INVALID KEY CONTINUE END-WRITE
           CLOSE IXF
      *> ---- L1: the omitted KEY phrase implies EQUAL TO the prime key
           OPEN INPUT IXF
           MOVE "AB02" TO IX-KEY
           START IXF
               INVALID KEY DISPLAY "L1INV=YES"
               NOT INVALID KEY DISPLAY "L1INV=NO"
           END-START
           DISPLAY "L1S=" ST-IX
           READ IXF NEXT AT END CONTINUE END-READ
           DISPLAY "L1K=" IX-KEY
           DISPLAY "L1V=" IX-VAL
           READ IXF NEXT AT END CONTINUE END-READ
           DISPLAY "L1N=" IX-KEY
      *> ---- L2: EQUAL, not >= — a value between two records fails
           MOVE "AB99" TO IX-KEY
           START IXF
               INVALID KEY DISPLAY "L2INV=YES"
               NOT INVALID KEY DISPLAY "L2INV=NO"
           END-START
           DISPLAY "L2S=" ST-IX
      *> ---- L3: the complement — the same value under an explicit >=
           MOVE "AB99" TO IX-KEY
           START IXF KEY IS >= IX-KEY
               INVALID KEY DISPLAY "L3INV=YES"
               NOT INVALID KEY DISPLAY "L3INV=NO"
           END-START
           DISPLAY "L3S=" ST-IX
           READ IXF NEXT AT END CONTINUE END-READ
           DISPLAY "L3K=" IX-KEY
           CLOSE IXF
           EXIT PROGRAM.
       END PROGRAM PB358STK.
      *>--- test
      *> id: pb370_start_indexed_reverse
      *> rules: [GR-14.9.41.4-17]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.41.4 GR17 (INDEXED FILES). START behaves as if:
      *>   b) the first temporary area's length is the LENGTH value if
      *>      specified, else the length of data-name-1;
      *>   c) for EQUAL, GREATER, NOT LESS or GREATER OR EQUAL "the file
      *>      is searched sequentially", and d) for LESS, NOT GREATER or
      *>      LESS OR EQUAL "the file is searched in reverse order", the
      *>      key of reference of each record "truncated to the same
      *>      length as the first";
      *>   e) the comparison is made "with the second temporary area on
      *>      the left hand side", and then
      *>      1. "The file position indicator is set to the value of the
      *>         key of reference in the first logical record whose key
      *>         satisfies the comparison", or
      *>      2. no record satisfies it: the invalid key condition
      *>         exists.
      *> GR15: with the KEY phrase omitted the START behaves as KEY IS
      *> EQUAL TO the prime record key.
      *> FX holds prime keys AAA100, BBB200 and CCC300. Each START is
      *> followed by READ NEXT, which delivers the record the file
      *> position indicator names, so its key prints outright.
      *>   EQ   no KEY phrase, X-KEY = BBB200: GR15's EQUAL -> BBB200.
      *>   GT   KEY > BBB200: forward -> CCC300.
      *>   LT   KEY < BBB999: REVERSE (d) -> BBB200, the LARGEST key
      *>        below BBB999. A forward search would find AAA100 first,
      *>        so this is the leg that tells d) from c).
      *>   EQ3  KEY = BBB999 WITH LENGTH 3: both areas are truncated to
      *>        3 characters (b, c), BBB = BBB -> BBB200; untruncated,
      *>        no key equals BBB999 and the START would be '23'.
      *>   NG3  KEY NOT GREATER CCA WITH LENGTH 3 (the area holds
      *>        CCAZZZ): reverse over the truncated keys AAA, BBB, CCC;
      *>        CCC > CCA, so the first satisfying key in reverse is
      *>        BBB -> BBB200 (forward would give AAA100).
      *>   LT0  KEY < AAA000: nothing is below, e) 2. -> INVALID KEY,
      *>        '23'.
      *> The WITH LENGTH phrase and the reverse operators are COBOL-2002
      *> introductions, so this golden runs at 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB370SI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FX ASSIGN TO "pb370si.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS X-KEY
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD FX.
       01 X-REC.
          05 X-KEY PIC X(6).
          05 X-VAL PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT FX
           MOVE "AAA100" TO X-KEY MOVE "V100" TO X-VAL WRITE X-REC
           MOVE "BBB200" TO X-KEY MOVE "V200" TO X-VAL WRITE X-REC
           MOVE "CCC300" TO X-KEY MOVE "V300" TO X-VAL WRITE X-REC
           CLOSE FX
           OPEN INPUT FX
           MOVE "BBB200" TO X-KEY
           START FX
               INVALID KEY DISPLAY "EQ INVALID"
           END-START
           READ FX NEXT AT END DISPLAY "EQ AT END" END-READ
           DISPLAY "EQ " ST " " X-KEY " " X-VAL
           MOVE "BBB200" TO X-KEY
           START FX KEY > X-KEY
               INVALID KEY DISPLAY "GT INVALID"
           END-START
           READ FX NEXT AT END DISPLAY "GT AT END" END-READ
           DISPLAY "GT " ST " " X-KEY " " X-VAL
           MOVE "BBB999" TO X-KEY
           START FX KEY < X-KEY
               INVALID KEY DISPLAY "LT INVALID"
           END-START
           READ FX NEXT AT END DISPLAY "LT AT END" END-READ
           DISPLAY "LT " ST " " X-KEY " " X-VAL
           MOVE "BBB999" TO X-KEY
           START FX KEY = X-KEY WITH LENGTH 3
               INVALID KEY DISPLAY "EQ3 INVALID"
           END-START
           READ FX NEXT AT END DISPLAY "EQ3 AT END" END-READ
           DISPLAY "EQ3 " ST " " X-KEY " " X-VAL
           MOVE "CCAZZZ" TO X-KEY
           START FX KEY IS NOT GREATER THAN X-KEY WITH LENGTH 3
               INVALID KEY DISPLAY "NG3 INVALID"
           END-START
           READ FX NEXT AT END DISPLAY "NG3 AT END" END-READ
           DISPLAY "NG3 " ST " " X-KEY " " X-VAL
           MOVE "AAA000" TO X-KEY
           START FX KEY < X-KEY
               INVALID KEY DISPLAY "LT0 INVALID"
               NOT INVALID KEY DISPLAY "LT0 FOUND"
           END-START
           DISPLAY "LT0 " ST
           CLOSE FX
           GOBACK.
       END PROGRAM PB370SI.
      *>--- test
      *> id: pb3334_start_indexed_tree_operators
      *> rules: [GR-14.9.41.4-17, GR-14.9.41.4-7, GR-14.9.30.4-21, GR-14.9.30.4-26, GR-14.9.30.4-27, GR-9.1.14-2, GR-9.1.14-3, GR-9.1.14-4, GR-14.9.49.4-6, GR-9.1.13.7-6]
      *> accept: [2002, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB3334 - START on an INDEXED file whose keys are B+
      *> trees (docs/rearchitecture/DESIGN-runtime-library.md 2.2.1.4):
      *> every relational operator, a FULL key and a PARTIAL one (a
      *> data item at the key's leftmost positions, shorter than the
      *> key), found and not found, on the prime key and on an
      *> alternate key WITH DUPLICATES, with and without a FILE STATUS
      *> item and a USE declarative. LESS and its kin are 2002's.
      *> The rules (each quotation checked with scripts/spec/cite.py):
      *>   14.9.41.4 GR17 b) - the first temporary area has "the
      *>     length of data-name-1"; d) "This second temporary area is
      *>     truncated to the same length as the first"; e) the first
      *>     record whose key satisfies the comparison, the LESS
      *>     relations searching "in reverse order"; e) 1. "The file
      *>     position indicator is set to the value of the key of
      *>     reference in the first logical record whose key satisfies
      *>     the comparison". GR7 - a failed START leaves "no valid
      *>     record position", which 9.1.13.7 6) a) reads back as 46.
      *>   14.9.30.4 GR21 d) - after a START the next READ compares the
      *>     key ALONE, so it delivers the START's record (NEXT) or the
      *>     last of its duplicates (PREVIOUS); GR26 - duplicates come
      *>     in the order they were released; GR27 a) - '02' when the
      *>     next record in the walk has the same alternate key value.
      *>   9.1.14 2) - with an INVALID KEY phrase "any applicable
      *>     exception processing statements are not executed"; 3) -
      *>     without one they ARE; 4) - with neither, control goes to
      *>     the end of the statement. 14.9.49.4 GR6 a) - the USE
      *>     procedure runs "unless an AT END or INVALID KEY phrase
      *>     takes precedence".
      *> WHY EACH LEG CAN FAIL. P1-P5 walk the five operators with a
      *> 2-position partial key: a seek that compared whole keys finds
      *> nothing for "=" (no key is "AB") and the wrong record for the
      *> LESS ones. F1-F4 are whole keys: F1/F3 must answer 23 with
      *> INVALID KEY taken and NOT INVALID KEY not, and the READ after
      *> each must answer 46, not deliver a stale position. D1 walks
      *> the DDDD duplicates in release order (AA10 AB20 AB10), not
      *> prime order; D2 walks them back from the LAST released. U1-U3
      *> use the second connector, which has no FILE STATUS: U1 is
      *> found (no declarative), U2 is not found and has no INVALID
      *> KEY phrase, so the USE procedure runs and control continues
      *> (9.1.14 3)), U3 is not found WITH the phrase, which takes
      *> precedence over the procedure (9.1.14 2)).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3334ST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb3334st.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K1
               ALTERNATE RECORD KEY IS A1 WITH DUPLICATES
               FILE STATUS IS FS1.
           SELECT F2 ASSIGN TO "pb3334st.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K2
               ALTERNATE RECORD KEY IS A2 WITH DUPLICATES.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1.
          05 K1.
             10 K1H PIC XX.
             10 K1T PIC XX.
          05 A1     PIC X(4).
       FD F2.
       01 R2.
          05 K2.
             10 K2H PIC XX.
             10 K2T PIC XX.
          05 A2     PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS1       PIC XX.
       01 TAG       PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       F2-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F2.
       F2-ERR-P.
           DISPLAY TAG " USE F2".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT F1
           MOVE "AA10DDDD" TO R1 WRITE R1
           MOVE "AB20DDDD" TO R1 WRITE R1
           MOVE "AA20CCCC" TO R1 WRITE R1
           MOVE "AB10DDDD" TO R1 WRITE R1
           MOVE "AC10EEEE" TO R1 WRITE R1
           CLOSE F1
           OPEN INPUT F1
           MOVE "P1" TO TAG MOVE "AB" TO K1H
           START F1 KEY IS EQUAL TO K1H
               INVALID KEY DISPLAY "P1 INVALID " FS1
               NOT INVALID KEY PERFORM SHOW-NEXT
           END-START
           MOVE "P2" TO TAG MOVE "AB" TO K1H
           START F1 KEY IS GREATER THAN K1H
               INVALID KEY DISPLAY "P2 INVALID " FS1
               NOT INVALID KEY PERFORM SHOW-NEXT
           END-START
           MOVE "P3" TO TAG MOVE "AB" TO K1H
           START F1 KEY IS NOT LESS THAN K1H
               INVALID KEY DISPLAY "P3 INVALID " FS1
               NOT INVALID KEY PERFORM SHOW-NEXT
           END-START
           MOVE "P4" TO TAG MOVE "AB" TO K1H
           START F1 KEY IS LESS THAN K1H
               INVALID KEY DISPLAY "P4 INVALID " FS1
               NOT INVALID KEY PERFORM SHOW-NEXT
           END-START
           MOVE "P5" TO TAG MOVE "AB" TO K1H
           START F1 KEY IS LESS THAN OR EQUAL TO K1H
               INVALID KEY DISPLAY "P5 INVALID " FS1
               NOT INVALID KEY PERFORM SHOW-NEXT
           END-START
           MOVE "F1" TO TAG MOVE "AB15" TO K1
           START F1 KEY IS EQUAL TO K1
               INVALID KEY DISPLAY "F1 INVALID " FS1
               NOT INVALID KEY PERFORM SHOW-NEXT
           END-START
           PERFORM SHOW-NEXT
           MOVE "F2" TO TAG MOVE "AB15" TO K1
           START F1 KEY IS GREATER THAN OR EQUAL TO K1
               INVALID KEY DISPLAY "F2 INVALID " FS1
               NOT INVALID KEY PERFORM SHOW-NEXT
           END-START
           MOVE "F3" TO TAG MOVE "AA10" TO K1
           START F1 KEY IS LESS THAN K1
               INVALID KEY DISPLAY "F3 INVALID " FS1
               NOT INVALID KEY PERFORM SHOW-NEXT
           END-START
           PERFORM SHOW-NEXT
           MOVE "F4" TO TAG MOVE "AB15" TO K1
           START F1 KEY IS LESS THAN K1
               INVALID KEY DISPLAY "F4 INVALID " FS1
               NOT INVALID KEY PERFORM SHOW-NEXT
           END-START
           MOVE "D1" TO TAG MOVE "DDDD" TO A1
           START F1 KEY IS EQUAL TO A1
               INVALID KEY DISPLAY "D1 INVALID " FS1
           END-START
           PERFORM SHOW-NEXT 3 TIMES
           MOVE "D2" TO TAG MOVE "DDDD" TO A1
           START F1 KEY IS LESS THAN OR EQUAL TO A1
               INVALID KEY DISPLAY "D2 INVALID " FS1
           END-START
           PERFORM SHOW-PREVIOUS 4 TIMES
           CLOSE F1
           OPEN INPUT F2
           MOVE "U1" TO TAG MOVE "AC" TO K2H
           START F2 KEY IS EQUAL TO K2H
           DISPLAY "U1 CONTINUES"
           MOVE "U2" TO TAG MOVE "ZZ" TO K2H
           START F2 KEY IS EQUAL TO K2H
           DISPLAY "U2 CONTINUES"
           MOVE "U3" TO TAG MOVE "ZZ" TO K2H
           START F2 KEY IS EQUAL TO K2H
               INVALID KEY DISPLAY "U3 INVALID KEY"
           END-START
           CLOSE F2
           GOBACK.
       SHOW-NEXT.
           READ F1 NEXT RECORD
               AT END DISPLAY TAG " READ AT END " FS1
               NOT AT END DISPLAY TAG " READ " R1 " " FS1
           END-READ
           PERFORM SHOW-FAILURE.
       SHOW-PREVIOUS.
           READ F1 PREVIOUS RECORD
               AT END DISPLAY TAG " PREV AT END " FS1
               NOT AT END DISPLAY TAG " PREV " R1 " " FS1
           END-READ
           PERFORM SHOW-FAILURE.
       SHOW-FAILURE.
           IF FS1 NOT = "00" AND FS1 NOT = "02" AND FS1 NOT = "10"
               DISPLAY TAG " READ STATUS " FS1
           END-IF.
       END PROGRAM PB3334ST.
      *>--- test
      *> id: pb356_start_first_last_indexed
      *> rules: [GR-14.9.41.4-18, GR-14.9.41.4-19]
      *> accept: [2002]
      *> portable: unverified
      *> constructs: [start-first-last-2002]
      *>---
      *> ISO 14.9.41.4 GR18 and GR19 - START FIRST / START LAST on an
      *> INDEXED file, and the KEY OF REFERENCE they leave behind.
      *> GR18 - "If FIRST is specified, the file position indicator is
      *>   set to the value of the primary key of the first existing
      *>   logical record in the physical file and the key of reference
      *>   is set to the primary key.  If no records exist in the file,
      *>   the I-O status value in the file connector referenced by
      *>   file-name-1 is set to '23', the invalid key condition
      *>   exists, and the execution of the START statement is
      *>   unsuccessful."
      *> GR19 - the same for LAST and "the last existing logical
      *>   record in the physical file".
      *> THE PRIMARY KEY IS NAMED TWICE IN EACH RULE: it orders the
      *> search AND it becomes the key of reference, so every
      *> subsequent sequential READ walks the PRIME ordering
      *> (14.9.41.4 GR16 last sentence; 14.9.30.4 GR21 b) "Otherwise,
      *> the key of reference is set to the last key of reference in
      *> the file position indicator").
      *> The file is built so the two orderings are EXACTLY INVERTED
      *> and the alternate additionally carries a duplicate pair:
      *>   prime 01 alt CC / prime 02 alt BB / prime 03 alt BB /
      *>   prime 04 alt AA
      *> so prime order is 01 02 03 04 and alternate order is
      *> AA(04) BB(02) BB(03) CC(01).  Every START below runs with the
      *> ALTERNATE established as the key of reference first (a
      *> successful START KEY IS EQUAL, 14.9.41.4 GR16), so an answer
      *> taken under the inherited key of reference is a DIFFERENT
      *> record in every case.
      *>   L1 START LAST then READ NEXT.  GR19 puts "04" in the file
      *>     position indicator; 14.9.30.4 GR21 d) 1. makes the READ
      *>     deliver the first record whose key of reference is >= it,
      *>     which is 04 itself.  L2 then has no record with a greater
      *>     prime key: at end, '10' (14.9.30.4 GR24).
      *>   F1..F4 START FIRST then four READ NEXTs: 01, 02, 03, 04 -
      *>     the prime ordering, which is what GR18's "the key of
      *>     reference is set to the primary key" buys.  Each carries
      *>     '00', not '02': 14.9.30.4 GR27 raises '02' only when "the
      *>     key of reference is an alternate record key", and the
      *>     duplicate BB pair would raise it on the F2 read if the
      *>     alternate had survived the START.
      *>   EF/EL a file with no records at all - both phrases take the
      *>     INVALID KEY imperative and set '23', GR18/GR19's own
      *>     second sentence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P356IXFL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "pb356ixfl.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-PRIME
               ALTERNATE RECORD KEY IS IX-ALT WITH DUPLICATES
               FILE STATUS IS ST.
           SELECT EXF ASSIGN TO "pb356ixfe.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS EX-PRIME
               FILE STATUS IS ET.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 IX-PRIME PIC XX.
          05 IX-ALT   PIC XX.
       FD EXF.
       01 EX-REC.
          05 EX-PRIME PIC XX.
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       01 ET PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT IXF
           MOVE "01" TO IX-PRIME
           MOVE "CC" TO IX-ALT
           WRITE IX-REC
           MOVE "02" TO IX-PRIME
           MOVE "BB" TO IX-ALT
           WRITE IX-REC
           MOVE "03" TO IX-PRIME
           MOVE "BB" TO IX-ALT
           WRITE IX-REC
           MOVE "04" TO IX-PRIME
           MOVE "AA" TO IX-ALT
           WRITE IX-REC
           CLOSE IXF
           OPEN OUTPUT EXF
           CLOSE EXF
      *> ---- LAST after an ALTERNATE key of reference (GR19) ------
           OPEN INPUT IXF
           DISPLAY "OPEN=" ST
           PERFORM ESTABLISH-ALT
           START IXF LAST
               INVALID KEY DISPLAY "L-INV"
               NOT INVALID KEY DISPLAY "L-OK"
           END-START
           DISPLAY "LS=" ST
           READ IXF NEXT AT END DISPLAY "L1-END" END-READ
           DISPLAY "L1=" IX-PRIME "/" IX-ALT "/" ST
           READ IXF NEXT AT END DISPLAY "L2-END" END-READ
           DISPLAY "L2=" ST
      *> ---- FIRST after an ALTERNATE key of reference (GR18) -----
           PERFORM ESTABLISH-ALT
           START IXF FIRST
               INVALID KEY DISPLAY "F-INV"
               NOT INVALID KEY DISPLAY "F-OK"
           END-START
           DISPLAY "FS=" ST
           READ IXF NEXT AT END DISPLAY "F1-END" END-READ
           DISPLAY "F1=" IX-PRIME "/" IX-ALT "/" ST
           READ IXF NEXT AT END DISPLAY "F2-END" END-READ
           DISPLAY "F2=" IX-PRIME "/" IX-ALT "/" ST
           READ IXF NEXT AT END DISPLAY "F3-END" END-READ
           DISPLAY "F3=" IX-PRIME "/" IX-ALT "/" ST
           READ IXF NEXT AT END DISPLAY "F4-END" END-READ
           DISPLAY "F4=" IX-PRIME "/" IX-ALT "/" ST
           CLOSE IXF
      *> ---- a file with no records at all (GR18/GR19 sentence 2) --
           OPEN INPUT EXF
           DISPLAY "EOPEN=" ET
           START EXF FIRST
               INVALID KEY DISPLAY "EF-INV"
               NOT INVALID KEY DISPLAY "EF-OK"
           END-START
           DISPLAY "EF=" ET
           START EXF LAST
               INVALID KEY DISPLAY "EL-INV"
               NOT INVALID KEY DISPLAY "EL-OK"
           END-START
           DISPLAY "EL=" ET
           CLOSE EXF
           GOBACK.
       ESTABLISH-ALT.
      *> 14.9.41.4 GR16 - the KEY phrase's key becomes the key of
      *> reference, and it is the ALTERNATE here.  "BB" is the
      *> duplicate pair's value, so the START succeeds on 02.
           MOVE "BB" TO IX-ALT
           START IXF KEY IS EQUAL TO IX-ALT
               INVALID KEY DISPLAY "ALT-INV"
           END-START
           DISPLAY "ALT=" ST.
       END PROGRAM P356IXFL.
      *>--- test
      *> id: pb356_start_first_last_suppressed
      *> rules: [GR-14.9.41.4-18, GR-14.9.41.4-19]
      *> accept: [2023]
      *> portable: unverified
      *> constructs: [start-first-last-2002]
      *>---
      *> ISO 14.9.41.4 GR18/GR19 meet 12.4.5.6.4 GR6 - START FIRST and
      *> START LAST see EVERY record, including the ones an ALTERNATE
      *> RECORD KEY's SUPPRESS WHEN phrase withholds.
      *> GR18 - "the file position indicator is set to the value of the
      *>   primary key of the first existing logical record in the
      *>   physical file and the key of reference is set to the primary
      *>   key"; GR19 the same for LAST and the last existing record.
      *> 12.4.5.6.4 GR6 - "Alternate record key suppression specifies
      *>   that an ALTERNATE RECORD KEY ACCESS PATH to a particular
      *>   record shall not be provided when the value of data-name-1
      *>   or record-key-name-1 in that record is equal to literal-1."
      *> The suppression is a property of the ALTERNATE path alone, so
      *> a FIRST/LAST that ran under an inherited alternate key of
      *> reference would not merely order the file wrongly - it would
      *> not see the suppressed records AT ALL.
      *> SX has RECORD KEY SX-PRIME and ALTERNATE SX-ALT WITH
      *> DUPLICATES SUPPRESS WHEN "ZZ"; the records are
      *>   prime 01 alt ZZ (suppressed) / prime 02 alt MM /
      *>   prime 03 alt ZZ (suppressed)
      *> so the ALTERNATE path offers exactly one record, 02, while
      *> the physical file holds three.
      *>   A  START KEY IS EQUAL TO SX-ALT on "MM" succeeds and makes
      *>      the ALTERNATE the key of reference (14.9.41.4 GR16).
      *>   F1..F3  START FIRST then three READ NEXTs: GR18 positions on
      *>      primary key "01" - a record with NO alternate path - and
      *>      the reads walk 01, 02, 03 in prime order.  F4 is at end
      *>      ('10', 14.9.30.4 GR24).
      *>   L1  START LAST then READ NEXT: GR19 positions on primary key
      *>      "03", also a suppressed one, and the read delivers it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P356IXSP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SXF ASSIGN TO "pb356ixsp.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS SX-PRIME
               ALTERNATE RECORD KEY IS SX-ALT WITH DUPLICATES
                   SUPPRESS WHEN "ZZ"
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD SXF.
       01 SX-REC.
          05 SX-PRIME PIC XX.
          05 SX-ALT   PIC XX.
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT SXF
           MOVE "01" TO SX-PRIME
           MOVE "ZZ" TO SX-ALT
           WRITE SX-REC
           MOVE "02" TO SX-PRIME
           MOVE "MM" TO SX-ALT
           WRITE SX-REC
           MOVE "03" TO SX-PRIME
           MOVE "ZZ" TO SX-ALT
           WRITE SX-REC
           CLOSE SXF
           OPEN INPUT SXF
           DISPLAY "OPEN=" ST
      *> ---- the ALTERNATE becomes the key of reference (GR16) ----
           MOVE "MM" TO SX-ALT
           START SXF KEY IS EQUAL TO SX-ALT
               INVALID KEY DISPLAY "A-INV"
               NOT INVALID KEY DISPLAY "A-OK"
           END-START
           DISPLAY "A=" ST
      *> ---- FIRST sees the suppressed record 01 (GR18) -----------
           START SXF FIRST
               INVALID KEY DISPLAY "F-INV"
               NOT INVALID KEY DISPLAY "F-OK"
           END-START
           DISPLAY "FS=" ST
           READ SXF NEXT AT END DISPLAY "F1-END" END-READ
           DISPLAY "F1=" SX-PRIME "/" SX-ALT "/" ST
           READ SXF NEXT AT END DISPLAY "F2-END" END-READ
           DISPLAY "F2=" SX-PRIME "/" SX-ALT "/" ST
           READ SXF NEXT AT END DISPLAY "F3-END" END-READ
           DISPLAY "F3=" SX-PRIME "/" SX-ALT "/" ST
           READ SXF NEXT AT END DISPLAY "F4-END" END-READ
           DISPLAY "F4=" ST
      *> ---- LAST sees the suppressed record 03 (GR19) ------------
           MOVE "MM" TO SX-ALT
           START SXF KEY IS EQUAL TO SX-ALT
               INVALID KEY DISPLAY "A2-INV"
           END-START
           DISPLAY "A2=" ST
           START SXF LAST
               INVALID KEY DISPLAY "L-INV"
               NOT INVALID KEY DISPLAY "L-OK"
           END-START
           DISPLAY "LS=" ST
           READ SXF NEXT AT END DISPLAY "L1-END" END-READ
           DISPLAY "L1=" SX-PRIME "/" SX-ALT "/" ST
           CLOSE SXF
           GOBACK.
       END PROGRAM P356IXSP.
