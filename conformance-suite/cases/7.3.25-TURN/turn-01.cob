      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1c33_turn_io_warning_explicit_only
      *> rules: [GR-7.3.25.4-3, GR-7.3.25.4-4]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO §2023:7.3.25.4 GR4 — EC-I-O-WARNING only explicitly on/off
      *> GR4: "The exception-name EC-I-O-WARNING may be turned on only
      *> by specifying it explicitly within a TURN directive or by its
      *> presence in a WHEN phrase in an exception-checking PERFORM
      *> statement. Similarly, it may be turned off only by an explicit
      *> TURN directive or the end of an exception-checking PERFORM
      *> statement."
      *>   cite.py: OK  §2023:7.3.25.4 GR4  (General rules)
      *> Also pins the EC-I-O-WARNING exclusion of GR2 (EC-ALL) and GR3
      *> (level-2 EC-I-O):
      *>   cite.py: OK  §2023:7.3.25.4 GR2  (General rules)
      *>   cite.py: OK  §2023:7.3.25.4 GR3  (General rules)
      *> Supporting: §2023:9.1.13.2 GR4a - OPEN of an OPTIONAL file that is
      *> not present succeeds with I-O status 05 (INPUT mode creates
      *> nothing, so every OPEN INPUT here gives 05); §2023:9.1.13.1 "The
      *> exception-name for successful completion with an I-O status
      *> value that is not '00' is EC-I-O-WARNING" (cite.py: OK
      *> §2023:9.1.13.1); §2023:15.33.3 RV1 EXCEPTION-STATUS is the 31-character
      *> last exception status, spaces when none (cite.py: OK
      *> §2023:15.33.3 RV1). SET LAST EXCEPTION TO OFF clears it before each
      *> observation so every line stands alone.
      *> DERIVATION (every OPEN INPUT F2 yields FS=05):
      *>   T1 after TURN EC-ALL ON: GR2 excludes the warning -> []
      *>   T2 after TURN EC-I-O ON: GR3 excludes the warning -> []
      *>   T3 after TURN EC-I-O-WARNING ON: explicit -> [EC-I-O-WARNING]
      *>   T4 after TURN EC-ALL OFF: not an explicit OFF for the
      *>      warning, so it stays on -> [EC-I-O-WARNING]
      *>   T5 after TURN EC-I-O OFF: likewise -> [EC-I-O-WARNING]
      *>   T6 after TURN EC-I-O-WARNING OFF: explicit -> []
      *>   Q1 PERFORM ... WHEN EC-I-O-WARNING: the WHEN turns it on for
      *>      imperative-statement-1, so the OPEN raises it and the WHEN
      *>      runs -> "Q1 WHEN [EC-I-O-WARNING]"; the end of the PERFORM
      *>      turns it off, so the next OPEN -> "Q1 AFTER ... []"
      *>   Q2 PERFORM ... WHEN EC-I-O: not an explicit presence of the
      *>      warning -> no WHEN line, "Q2 ... []"
      *>   Q3 PERFORM ... WHEN EC-ALL: likewise -> no WHEN line, "Q3 []"
      *> EDITION: EC-I-O-WARNING and the exception-checking PERFORM are
      *> COBOL-2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C33E.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL F2 ASSIGN TO "L1C33E-NOSUCH.DAT"
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F2.
       01 R2 PIC X(5).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       M1.
       >>TURN EC-ALL CHECKING ON
           SET LAST EXCEPTION TO OFF.
           OPEN INPUT F2.
           DISPLAY "T1 FS=" FS " [" FUNCTION EXCEPTION-STATUS "]".
           CLOSE F2.
       >>TURN EC-I-O CHECKING ON
           SET LAST EXCEPTION TO OFF.
           OPEN INPUT F2.
           DISPLAY "T2 FS=" FS " [" FUNCTION EXCEPTION-STATUS "]".
           CLOSE F2.
       >>TURN EC-I-O-WARNING CHECKING ON
           SET LAST EXCEPTION TO OFF.
           OPEN INPUT F2.
           DISPLAY "T3 FS=" FS " [" FUNCTION EXCEPTION-STATUS "]".
           CLOSE F2.
       >>TURN EC-ALL CHECKING OFF
           SET LAST EXCEPTION TO OFF.
           OPEN INPUT F2.
           DISPLAY "T4 FS=" FS " [" FUNCTION EXCEPTION-STATUS "]".
           CLOSE F2.
       >>TURN EC-I-O CHECKING OFF
           SET LAST EXCEPTION TO OFF.
           OPEN INPUT F2.
           DISPLAY "T5 FS=" FS " [" FUNCTION EXCEPTION-STATUS "]".
           CLOSE F2.
       >>TURN EC-I-O-WARNING CHECKING OFF
           SET LAST EXCEPTION TO OFF.
           OPEN INPUT F2.
           DISPLAY "T6 FS=" FS " [" FUNCTION EXCEPTION-STATUS "]".
           CLOSE F2.
           SET LAST EXCEPTION TO OFF.
           PERFORM
               OPEN INPUT F2
             WHEN EC-I-O-WARNING
               DISPLAY "Q1 WHEN [" FUNCTION EXCEPTION-STATUS "]"
           END-PERFORM.
           CLOSE F2.
           SET LAST EXCEPTION TO OFF.
           OPEN INPUT F2.
           DISPLAY "Q1 AFTER FS=" FS " [" FUNCTION EXCEPTION-STATUS
               "]".
           CLOSE F2.
           SET LAST EXCEPTION TO OFF.
           PERFORM
               OPEN INPUT F2
             WHEN EC-I-O
               DISPLAY "Q2 WHEN [" FUNCTION EXCEPTION-STATUS "]"
           END-PERFORM.
           DISPLAY "Q2 FS=" FS " [" FUNCTION EXCEPTION-STATUS "]".
           CLOSE F2.
           SET LAST EXCEPTION TO OFF.
           PERFORM
               OPEN INPUT F2
             WHEN EC-ALL
               DISPLAY "Q3 WHEN [" FUNCTION EXCEPTION-STATUS "]"
           END-PERFORM.
           DISPLAY "Q3 FS=" FS " [" FUNCTION EXCEPTION-STATUS "]".
           CLOSE F2.
           GOBACK.
       END PROGRAM L1C33E.
      *>--- test
      *> id: pb963_turn_file_name_arms
      *> rules: [GR-7.3.25.4-3, GR-7.3.25.4-5, GR-7.3.25.4-6, GR-7.3.25.4-8]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB963 - >>TURN file-name-1, both arms (ISO 7.3.25.4)
      *> GR6: "if file-name-1 is specified, checking is enabled only for
      *> exception conditions associated with that file-name"
      *>   cite.py: OK  §2023:7.3.25.4 GR6  (General rules)
      *> GR8: "if file-name-1 is specified, checking is disabled only
      *> for exception conditions associated with that file-name"
      *>   cite.py: OK  §2023:7.3.25.4 GR8  (General rules)
      *> GR3: "If file-name-1 is specified, the effect is as if
      *> file-name-1 were specified for each of these exception-names"
      *>   cite.py: OK  §2023:7.3.25.4 GR3  (General rules)
      *> GR5: "If specified within a statement, the TURN directive does
      *> not apply to any phrase of that statement"
      *>   cite.py: OK  §2023:7.3.25.4 GR5  (General rules)
      *> Supporting: §2023:14.9.30.4 GR24a READ at end sets status '10'
      *> "and, if enabled, the EC-I-O-AT-END exception condition is set
      *> to exist" (cite.py: OK  §2023:14.9.30.4 GR24); §2023:14.9.39.4 GR28 SET
      *> LAST EXCEPTION TO OFF: "the last exception status is set to
      *> indicate no exception" (cite.py: OK  §2023:14.9.39.4 GR28);
      *> §2023:15.33.3 RV1 "If the last exception status indicates no
      *> exception, alphanumeric spaces are returned"
      *> (cite.py: OK  §2023:15.33.3 RV1).
      *> DERIVATION. F1 and F2 are empty; each phase reopens both,
      *> clears the last exception status, and READs each once to its
      *> at end condition. The AT END phrase shows EXCEPTION-STATUS: the
      *> name when checking was on for that READ (the condition is
      *> raised), spaces when it was off. Enablement is the fold of the
      *> TURNs that precede the READ in source order.
      *>   1 'EC-I-O-AT-END F1 ON' (GR6): F1 only -> F1 [AT-END] F2 [ ].
      *>   2 'EC-I-O-AT-END F2 ON' (GR6): adds F2; F1 keeps its prior
      *>     state (GR6 "remains enabled") -> both [AT-END].
      *>   3 'EC-I-O-AT-END F1 OFF' (GR8): F1 only
      *>     -> F1 [ ] F2 [AT-END].
      *>   4 'EC-I-O F2 OFF' (GR8 + GR3: the level-2 name with F2 is
      *>     every level-3 EC-I-O name with F2) -> both [ ].
      *>   5 'EC-I-O-AT-END ON', no file-name (GR6 for every file; GR8
      *>     "until another TURN directive ... with the ON phrase")
      *>     -> both [AT-END].
      *>   6 'EC-I-O-AT-END OFF', then 'EC-I-O-AT-END F1 F2 ON', then
      *>     'EC-I-O-AT-END F2 OFF' -> F1 [AT-END] F2 [ ].
      *>   7 'EC-I-O-AT-END OFF', then a READ F1 whose AT END phrase is
      *>     preceded by 'EC-I-O-AT-END F1 ON' (GR5): the TURN does not
      *>     apply to that READ or its phrase -> "7 F1 [ ]"; the READ
      *>     nested in the phrase is a succeeding statement -> "7 F1
      *>     INNER [AT-END]".
      *>   8 the statements after that READ are succeeding statements
      *>     too, and the TURN named only F1 -> F1 [AT-END] F2 [ ].
      *> An implementation that ignored file-name-1 would show F2
      *> enabled in 1 and 8, F2 disabled in 3 and F1 disabled in 6;
      *> one that let a file-scoped OFF outlive a later file-less ON
      *> would show spaces for both files in 5.
      *> EDITION: >>TURN, SET LAST EXCEPTION and FUNCTION
      *> EXCEPTION-STATUS are COBOL-2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB963A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB963A1.DAT".
           SELECT F2 ASSIGN TO "PB963A2.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(10).
       FD F2.
       01 R2 PIC X(10).
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT F1 F2.
           CLOSE F1 F2.
       >>TURN EC-I-O-AT-END F1 CHECKING ON
           OPEN INPUT F1 F2.
           SET LAST EXCEPTION TO OFF.
           READ F1 AT END
               DISPLAY "1 F1 [" FUNCTION EXCEPTION-STATUS "]".
           SET LAST EXCEPTION TO OFF.
           READ F2 AT END
               DISPLAY "1 F2 [" FUNCTION EXCEPTION-STATUS "]".
           CLOSE F1 F2.
       >>TURN EC-I-O-AT-END F2 CHECKING ON
           OPEN INPUT F1 F2.
           SET LAST EXCEPTION TO OFF.
           READ F1 AT END
               DISPLAY "2 F1 [" FUNCTION EXCEPTION-STATUS "]".
           SET LAST EXCEPTION TO OFF.
           READ F2 AT END
               DISPLAY "2 F2 [" FUNCTION EXCEPTION-STATUS "]".
           CLOSE F1 F2.
       >>TURN EC-I-O-AT-END F1 CHECKING OFF
           OPEN INPUT F1 F2.
           SET LAST EXCEPTION TO OFF.
           READ F1 AT END
               DISPLAY "3 F1 [" FUNCTION EXCEPTION-STATUS "]".
           SET LAST EXCEPTION TO OFF.
           READ F2 AT END
               DISPLAY "3 F2 [" FUNCTION EXCEPTION-STATUS "]".
           CLOSE F1 F2.
       >>TURN EC-I-O F2 CHECKING OFF
           OPEN INPUT F1 F2.
           SET LAST EXCEPTION TO OFF.
           READ F1 AT END
               DISPLAY "4 F1 [" FUNCTION EXCEPTION-STATUS "]".
           SET LAST EXCEPTION TO OFF.
           READ F2 AT END
               DISPLAY "4 F2 [" FUNCTION EXCEPTION-STATUS "]".
           CLOSE F1 F2.
       >>TURN EC-I-O-AT-END CHECKING ON
           OPEN INPUT F1 F2.
           SET LAST EXCEPTION TO OFF.
           READ F1 AT END
               DISPLAY "5 F1 [" FUNCTION EXCEPTION-STATUS "]".
           SET LAST EXCEPTION TO OFF.
           READ F2 AT END
               DISPLAY "5 F2 [" FUNCTION EXCEPTION-STATUS "]".
           CLOSE F1 F2.
       >>TURN EC-I-O-AT-END CHECKING OFF
       >>TURN EC-I-O-AT-END F1 F2 CHECKING ON
       >>TURN EC-I-O-AT-END F2 CHECKING OFF
           OPEN INPUT F1 F2.
           SET LAST EXCEPTION TO OFF.
           READ F1 AT END
               DISPLAY "6 F1 [" FUNCTION EXCEPTION-STATUS "]".
           SET LAST EXCEPTION TO OFF.
           READ F2 AT END
               DISPLAY "6 F2 [" FUNCTION EXCEPTION-STATUS "]".
           CLOSE F1 F2.
       >>TURN EC-I-O-AT-END CHECKING OFF
           OPEN INPUT F1 F2.
           SET LAST EXCEPTION TO OFF.
           READ F1
       >>TURN EC-I-O-AT-END F1 CHECKING ON
             AT END
               DISPLAY "7 F1 [" FUNCTION EXCEPTION-STATUS "]"
               CLOSE F1
               OPEN INPUT F1
               READ F1 AT END
                 DISPLAY "7 F1 INNER [" FUNCTION EXCEPTION-STATUS "]"
               END-READ
           END-READ.
           CLOSE F1 F2.
           OPEN INPUT F1 F2.
           SET LAST EXCEPTION TO OFF.
           READ F1 AT END
               DISPLAY "8 F1 [" FUNCTION EXCEPTION-STATUS "]".
           SET LAST EXCEPTION TO OFF.
           READ F2 AT END
               DISPLAY "8 F2 [" FUNCTION EXCEPTION-STATUS "]".
           CLOSE F1 F2.
           GOBACK.
       END PROGRAM PB963A.
      *>--- test
      *> id: l1c33_turn_level2_file_name
      *> rules: [GR-7.3.25.4-3, GR-7.3.25.4-6]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:7.3.25.4 GR3 — level-2 EC-I-O + file-name-1
      *> "With the exception of EC-I-O-WARNING, if exception-name-1 is
      *> one of the level-2 exception-names, the effect is as if that
      *> TURN directive were specified containing all exception-names
      *> that are subordinate to that level-2 exception-name. If
      *> file-name-1 is specified, the effect is as if file-name-1 were
      *> specified for each of these exception-names."
      *>   cite.py: OK  §2023:7.3.25.4 GR3  (General rules)
      *> Supporting: §2023:9.1.13.1 - an I-O status '1x' is associated with
      *> EC-I-O-AT-END; §2023:7.3.25.4 GR6 "if file-name-1 is specified,
      *> checking is enabled only for exception conditions associated
      *> with that file-name"; §2023:14.6.13.1.1 - a raised exception sets
      *> the last exception status; §2023:15.33.3 RV1 EXCEPTION-STATUS returns
      *> spaces "If the last exception status indicates no exception".
      *> DERIVATION. '>>TURN EC-I-O F1 CHECKING ON' is, by GR3, the same
      *> as naming every level-3 EC-I-O-* (among them EC-I-O-AT-END)
      *> each with F1.
      *>   READ F2 (empty) -> at end, status 10; checking is NOT on for
      *>     F2, so no exception is raised: "F2 AT END []" (EXCEPTION-
      *>     STATUS still spaces). An implementation dropping
      *>     file-name-1 would print EC-I-O-AT-END here.
      *>   READ F1 (empty) -> at end; EC-I-O-AT-END is enabled for F1 by
      *>     the level-2 expansion, so it is raised: "F1 AT END [EC-I-O-
      *>     AT-END]". An implementation not expanding the level-2 name
      *>     (or expanding it without the file-name) prints [] here.
      *> EDITION: >>TURN and FUNCTION EXCEPTION-STATUS are COBOL-2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C33D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "L1C33D1.DAT".
           SELECT F2 ASSIGN TO "L1C33D2.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(10).
       FD F2.
       01 R2 PIC X(10).
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT F1 F2.
           CLOSE F1 F2.
           OPEN INPUT F1 F2.
       >>TURN EC-I-O F1 CHECKING ON
           READ F2
               AT END
                 DISPLAY "F2 AT END [" FUNCTION EXCEPTION-STATUS "]"
           END-READ.
           READ F1
               AT END
                 DISPLAY "F1 AT END [" FUNCTION EXCEPTION-STATUS "]"
           END-READ.
           CLOSE F1 F2.
           GOBACK.
       END PROGRAM L1C33D.
      *>--- test
      *> id: l1c33_turn_within_statement
      *> rules: [GR-7.3.25.4-5]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:7.3.25.4 GR5 — TURN inside a statement: not its phrases
      *> "If specified within a statement, the TURN directive does not
      *> apply to any phrase of that statement. That TURN directive
      *> applies to any succeeding statement in the sequence of source
      *> lines, whether or not that succeeding statement is within the
      *> scope of the statement in which the TURN directive is
      *> specified."
      *>   cite.py: OK  §2023:7.3.25.4 GR5  (General rules)
      *> Supporting: §2023:14.7.5 4) "if the result of the arithmetic
      *> statement is a value further from zero than permitted for the
      *> associated resultant data item, the EC-SIZE-TRUNCATION
      *> exception condition is set to exist" (cite.py: OK  §2023:14.7.5 4));
      *> §2023:14.6.13.1.1 a raised (checked) exception sets the last
      *> exception status (cite.py: OK  §2023:14.6.13.1.1); §2023:15.33.3 RV1
      *> EXCEPTION-STATUS is spaces while no exception has been raised
      *> (cite.py: OK  §2023:15.33.3 RV1).
      *> DERIVATION. A and B are PIC 9 VALUE 9, so every ADD 1 is a size
      *> error (ON SIZE ERROR runs whether or not checking is on).
      *>   The outer ADD 1 TO A starts BEFORE the >>TURN, which sits
      *>   within that ADD statement, so the TURN does not apply to it
      *>   or to its ON SIZE ERROR phrase: no exception is raised,
      *>   the last exception status is still "none"
      *>   -> "P1 [<31 spaces>]".
      *>   The nested ADD 1 TO B inside the phrase is a SUCCEEDING
      *>   statement in source order, within the outer ADD's scope, so
      *>   EC-SIZE checking applies: EC-SIZE-TRUNCATION is raised and
      *>   its own ON SIZE ERROR shows it -> "P2 [EC-SIZE-TRUNCATION]".
      *>   A and B are unchanged (size error) -> "A=9 B=9".
      *> An implementation that applied the TURN to the enclosing ADD
      *> would show EC-SIZE-TRUNCATION on P1; one that ignored it for
      *> statements nested in that ADD would show spaces on P2.
      *> EDITION: >>TURN and FUNCTION EXCEPTION-STATUS are COBOL-2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C33F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 9.
       01 B PIC 9 VALUE 9.
       PROCEDURE DIVISION.
       M1.
           ADD 1 TO A
       >>TURN EC-SIZE CHECKING ON
             ON SIZE ERROR
               DISPLAY "P1 [" FUNCTION EXCEPTION-STATUS "]"
               ADD 1 TO B
                 ON SIZE ERROR
                   DISPLAY "P2 [" FUNCTION EXCEPTION-STATUS "]"
               END-ADD
           END-ADD.
           DISPLAY "A=" A " B=" B.
           GOBACK.
       END PROGRAM L1C33F.
      *>--- test
      *> id: turn-location-unspecified
      *> rules: [GR-7.3.25.4-7, RV-15.30.3-1, DOC-A.1-204]
      *> accept: [2002, 2014, 2023]
      *> implementor-defined: [204]
      *> constructs: [turn-directive-2002]
      *>---
      *> ISO 7.3.25.4 GR 7: "If the LOCATION phrase is not specified,
      *> the implementor shall specify whether this information is made
      *> available or not" (Annex A.1 item 204), two values, one
      *> expected output each. 15.30.3 rule 1: without saved location
      *> information EXCEPTION-LOCATION returns one alphanumeric space.
      *> The STRING overflows its receiver, so with EC-OVERFLOW-STRING
      *> checking on that condition is the last exception status.
       >>TURN EC-OVERFLOW-STRING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSTLOCU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-DST PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           STRING "ABCDEFG" DELIMITED BY SIZE INTO W-DST
               ON OVERFLOW CONTINUE
           END-STRING
           IF FUNCTION EXCEPTION-STATUS = "EC-OVERFLOW-STRING"
               DISPLAY "RAISED"
           ELSE
               DISPLAY "NOT RAISED"
           END-IF
           IF FUNCTION EXCEPTION-LOCATION = SPACE
               DISPLAY "LOCATION NOT AVAILABLE"
           ELSE
               DISPLAY "LOCATION AVAILABLE"
           END-IF
           GOBACK.
       END PROGRAM CSTLOCU.
      *>--- test
      *> id: l1_exception_no_location_arms
      *> rules: [GR-7.3.25.4-7, RV-15.30.3-1, RV-15.31.3-1, RV-15.32.3-1, DOC-A.1-139, DOC-A.1-204]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO §2023:15.30.3 RV1 / §2023:15.31.3 RV1 / §2023:15.32.3 RV1 - the NO-LOCATION
      *> arm, on BOTH of the enabling mechanisms the antecedent names:
      *> "the LOCATION option of the TURN directive or PERFORM statement
      *> that enabled checking for the exception condition associated
      *> with the last exception status is not specified and the
      *> implementor does not save the location information". One
      *> consequent per function:
      *>   §2023:15.30.3 RV1  EXCEPTION-LOCATION   -> one alphanumeric space
      *>   §2023:15.31.3 RV1  EXCEPTION-LOCATION-N -> one national space char
      *>   §2023:15.32.3 RV1  EXCEPTION-STATEMENT  -> 63 spaces
      *> WiseOwl COBOL saves no location information when LOCATION is absent
      *> - the §2023:7.3.25.4 GR7 determination ("If the LOCATION phrase is
      *> not specified, the implementor shall specify whether this
      *> information is made available or not"; Annex A.1 item 204) - so
      *> the antecedent holds on both legs and r1 governs both.
      *>
      *> LEG A - the TURN-directive leg. The >>TURN below carries no
      *> WITH LOCATION. §2023:14.9.43.4 GR8b: STRING sets EC-OVERFLOW-STRING
      *> when the pointer passes the receiver - 7 characters DELIMITED
      *> BY SIZE into a PIC X(3). Table 13 makes it nonfatal and
      *> §2023:14.6.13.1.4 GR1 hands control to ON OVERFLOW, so the run
      *> continues.
      *>
      *> LEG B - the PERFORM leg. No >>TURN names EC-USER-NOLOC, so
      *> §2023:14.9.28.4 GR14 supplies the implicit TURN directive before
      *> imperative-statement-1, and "If LOCATION is specified, that
      *> implicit TURN directive contains LOCATION" - which this PERFORM
      *> does not specify. §2023:14.6.13.1.1: "All user-defined exception
      *> conditions shall be nonfatal", so the WHEN phrase completes and
      *> execution continues at the end of the PERFORM (§2023:14.9.28.4
      *> GR20). §2023:14.6.13.1.1 also makes the last exception status a
      *> RUN-UNIT entity, so it is still readable after END-PERFORM.
      *>
      *> A-S / B-S are §2023:15.33.3 RV1's 31-character exception-name - the
      *> leg markers, and the proof that a condition really was raised.
      *> A-LL / A-NL / B-LL / B-NL are FUNCTION LENGTH of the returned
      *> value (§2023:15.50.4 RV3 counts alphanumeric character positions, r2
      *> counts national character positions), so 1 is exactly what "one
      *> ... space character" asserts. A-N / B-N are DISPLAY-OF of the
      *> national value and show the character itself is a space.
       >>TURN EC-OVERFLOW-STRING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1ECNL01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-DST PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           STRING "ABCDEFG" DELIMITED BY SIZE INTO WS-DST
               ON OVERFLOW CONTINUE
           END-STRING.
           DISPLAY "A-S=[" FUNCTION EXCEPTION-STATUS "]".
           DISPLAY "A-L=[" FUNCTION EXCEPTION-LOCATION "]".
           DISPLAY "A-LL="
               FUNCTION LENGTH(FUNCTION EXCEPTION-LOCATION).
           DISPLAY "A-N=["
               FUNCTION DISPLAY-OF(FUNCTION EXCEPTION-LOCATION-N) "]".
           DISPLAY "A-NL="
               FUNCTION LENGTH(FUNCTION EXCEPTION-LOCATION-N).
           DISPLAY "A-T=[" FUNCTION EXCEPTION-STATEMENT "]".
           PERFORM
               RAISE EXCEPTION EC-USER-NOLOC
           WHEN EC-USER-NOLOC
               CONTINUE
           END-PERFORM.
           DISPLAY "B-S=[" FUNCTION EXCEPTION-STATUS "]".
           DISPLAY "B-L=[" FUNCTION EXCEPTION-LOCATION "]".
           DISPLAY "B-LL="
               FUNCTION LENGTH(FUNCTION EXCEPTION-LOCATION).
           DISPLAY "B-N=["
               FUNCTION DISPLAY-OF(FUNCTION EXCEPTION-LOCATION-N) "]".
           DISPLAY "B-NL="
               FUNCTION LENGTH(FUNCTION EXCEPTION-LOCATION-N).
           DISPLAY "B-T=[" FUNCTION EXCEPTION-STATEMENT "]".
           GOBACK.
       END PROGRAM L1ECNL01.
      *>--- test
      *> id: pb5703_turn_exception_name_2014_set
      *> rules: [SR-7.3.25.3-2]
      *> accept: [2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5703 - exception-name-1 shall be one of the names the
      *> edition's own exception-conditions clause lists. §2002:14.5.12.1
      *> lacks EC-FUNCTION and its children, EC-BOUND-SET,
      *> EC-BOUND-TABLE-LIMIT, EC-DATA-NOT-FINITE, EC-DATA-OVERFLOW,
      *> EC-FLOW-SEARCH and EC-OO-ARG-OMITTED, which §2014:14.6.12.1 and
      *> §2023:14.6.13.1 list; so the TURN is accepted from 2014 and
      *> refused at 2002 (COBOL0878,
      *> wiseowl/diagnostics/pb5703_turn_exception_name_2014_set.json).
      *>   cite.py: OK  §2002:7.2.19.2 SR2  "Exception-name-1 shall be
      *>   one of the exception names listed in 14.5.12.1, Exception
      *>   conditions"
       >>TURN EC-FUNCTION CHECKING ON
       >>TURN EC-BOUND-SET CHECKING ON
       >>TURN EC-FLOW-SEARCH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5703TN.
       PROCEDURE DIVISION.
           DISPLAY "A".
           GOBACK.
       END PROGRAM PB5703TN.
      *>--- test
      *> id: pb5725_turn_name_with_two_files
      *> rules: [SR-7.3.25.3-3]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5725 - what "specified more than once" means in a
      *> TURN directive is the edition's. §2023:7.3.25.3 SR3: "No
      *> exception-name-1 and file-name-1 combination shall be specified
      *> more than once in a TURN directive."
      *>   cite.py: OK  §2023:7.3.25.3 SR3
      *> The directive below names EC-I-O twice, each time with another
      *> file-name, so no COMBINATION repeats and 2023 accepts it.
      *> §2002:7.2.19.2 SR3 and §2014:7.3.20.2 SR3 key on the name alone:
      *> "No exception-name shall be specified more than once in one TURN
      *> directive" (cite.py: OK for both), so at 2002 and 2014 the same
      *> directive is refused, COBOL0718
      *> (wiseowl/diagnostics/pb5725-turn-exception-name-repeated.json).
       >>TURN EC-I-O F1 EC-I-O F2 CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5725TF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb5725f1.dat" ORGANIZATION SEQUENTIAL.
           SELECT F2 ASSIGN TO "pb5725f2.dat" ORGANIZATION SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(4).
       FD F2.
       01 R2 PIC X(4).
       PROCEDURE DIVISION.
           DISPLAY "OK".
           GOBACK.
       END PROGRAM PB5725TF.
      *>--- test
      *> id: pb5599_turn_file_name_flag_85
      *> rules: [SR-7.3.3-6, SR-7.3.25.3-1]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5599 - FLAG-85 is a compiler-directive word of
      *> §2002:8.12 and §2014:8.12 only, so after EC-I-O it is not
      *> file-name-1 at 2002 and 2014 and the directive matches no
      *> format (COBOL0718,
      *> wiseowl/diagnostics/pb5599_turn_file_name_flag_85.json); at 2023
      *> it is an ordinary file-name and the directive is accepted.
      *>   cite.py: OK  §2002:7.2.19.2 SR1  "Any user-defined word that
      *>   duplicates a compiler-directive word is interpreted as a
      *>   compiler-directive word rather than as file-name-1"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5599TF.
       PROCEDURE DIVISION.
       >>TURN EC-I-O FLAG-85 CHECKING ON
           DISPLAY "A".
           GOBACK.
       END PROGRAM PB5599TF.
      *>--- test
      *> id: pb5599_turn_file_name_push
      *> rules: [SR-7.3.3-6, SR-7.3.25.3-1]
      *> accept: [2002, 2014]
      *> portable: unverified
      *>---
      *> kb/Work PB5599 - a user-defined word that duplicates a
      *> compiler-directive word is interpreted as that word rather than
      *> as file-name-1, and which words those are is the edition's own
      *> clause 8.12. PUSH is on §2023:8.12 only, so at 2002 and 2014 it is a
      *> file-name (the directive is accepted) and at 2023 the directive
      *> matches no format (COBOL0718,
      *> wiseowl/diagnostics/pb5599_turn_file_name_push.json).
      *>   cite.py: OK  §2002:7.2.19.2 SR1  "Any user-defined word that
      *>   duplicates a compiler-directive word is interpreted as a
      *>   compiler-directive word rather than as file-name-1"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5599TP.
       PROCEDURE DIVISION.
       >>TURN EC-I-O PUSH CHECKING ON
           DISPLAY "A".
           GOBACK.
       END PROGRAM PB5599TP.
