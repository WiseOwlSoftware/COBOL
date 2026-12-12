*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb134_delete_file_format2
*> rules: [GR-14.9.10.4-12, GR-14.9.10.4-18, FMT-14.9.10.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB134 - ISO 14.9.10.2 Format 2 whole: [OVERRIDE] {file-name-1}... with the OPTIONAL word
      *> ON absent from the exception phrase (5.2.3). GR12: two names execute as if one statement per name,
      *> in order; GR14: an absent file deletes successfully (status '05'), so no exception fires. GR18/19:
      *> OVERRIDE skips the fixed-file-attribute match - this implementation validates none (documented),
      *> so accepting the word is the obligation. The old grammar bound OVERRIDE as the file-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DF1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "df1a.dat".
           SELECT F2 ASSIGN TO "df1b.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(10).
       FD F2.
       01 R2 PIC X(10).
       PROCEDURE DIVISION.
       MAIN.
           DELETE FILE OVERRIDE F1 F2
               EXCEPTION DISPLAY "DEL-EXC"
           END-DELETE
           DISPLAY "DF-OK"
           GOBACK.
END PROGRAM DF1.
*>--- test
*> id: pb3237_delete_file_handled_warning_by_when_phrase_skips_not_on_exception
*> rules: [GR-14.9.10.4-14, GR-14.6.13.1.4-2]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB3237 - ISO 14.9.10.4 GR14: DELETE FILE of an absent file is SUCCESSFUL and sets '05'
      *>   (EC-I-O-WARNING, 9.1.13.1). The exception-checking PERFORM's WHEN EC-I-O-WARNING handles
      *>   it (14.6.13.1.4 2)): the WHEN runs, the PERFORM body continues (IN-BODY), and "If a
      *>   conditional phrase with a NOT phrase is specified in the interrupted statement, the
      *>   imperative-statement in that phrase is also not executed."
      *>   Each leg can fail: the NOT ON EXCEPTION line appearing is the old gate-less rendering.
      *>   cite.py: OK 14.6.13.1.4 2); OK 14.9.10.4 14)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3237B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL F1 ASSIGN TO "pb3237b-absent.dat"
               FILE STATUS IS FS1.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(8).
       WORKING-STORAGE SECTION.
       01 FS1 PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               DELETE FILE F1
                   ON EXCEPTION DISPLAY "ON EXCEPTION"
                   NOT ON EXCEPTION DISPLAY "NOT ON EXCEPTION RAN FS=" FS1
               END-DELETE
               DISPLAY "IN-BODY"
           WHEN EC-I-O-WARNING
               DISPLAY "WHEN " FS1
           END-PERFORM
           DISPLAY "AFTER DELETE FS=" FS1
           GOBACK.
END PROGRAM PB3237B.
*>--- test
*> id: pb3237_delete_file_handled_warning_by_use_declarative_skips_not_on_exception
*> rules: [GR-14.9.10.4-14, GR-14.6.13.1.4-3]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB3237 - ISO 14.9.10.4 GR14: DELETE FILE of an absent file is SUCCESSFUL and sets '05'
      *>   (EC-I-O-WARNING, 9.1.13.1). With that checking on, 14.6.13.1.4 3): the USE declarative
      *>   runs and "If a conditional phrase with a NOT phrase is specified in the interrupted
      *>   statement, the imperative-statement in that phrase is not executed." So the output is the
      *>   declarative line and the line after the statement - never the NOT ON EXCEPTION line.
      *>   Each leg can fail: the NOT ON EXCEPTION line appearing is the old gate-less rendering;
      *>   the ON EXCEPTION line appearing means '05' was taken for unsuccessful.
      *>   cite.py: OK 14.6.13.1.4 3); OK 14.9.10.4 14)
       >>TURN EC-I-O-WARNING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3237A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL F1 ASSIGN TO "pb3237a-absent.dat"
               FILE STATUS IS FS1.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(8).
       WORKING-STORAGE SECTION.
       01 FS1 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-WARNING.
       H-P.
           DISPLAY "DECLARATIVE RAN FS=" FS1.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DELETE FILE F1
               ON EXCEPTION DISPLAY "ON EXCEPTION"
               NOT ON EXCEPTION DISPLAY "NOT ON EXCEPTION RAN FS=" FS1
           END-DELETE
           DISPLAY "AFTER DELETE FS=" FS1
           GOBACK.
END PROGRAM PB3237A.
*>--- test
*> id: pb3237_delete_file_unhandled_warning_runs_not_on_exception
*> rules: [GR-14.9.10.4-14, GR-14.6.13.1.4-4]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB3237 control - ISO 14.9.10.4 GR14: DELETE FILE of an absent file is SUCCESSFUL ('05').
      *>   With EC-I-O-WARNING checking on but NO handler (no declarative, no WHEN), 14.6.13.1.4 4):
      *>   "Execution of the statement continues as specified in the rules for that statement" -
      *>   a successful completion, so NOT ON EXCEPTION runs and ON EXCEPTION does not. The gate
      *>   asks "was it handled", not "was it raised".
      *>   cite.py: OK 14.6.13.1.4 4); OK 14.9.10.4 14)
       >>TURN EC-I-O-WARNING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3237C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL F1 ASSIGN TO "pb3237c-absent.dat"
               FILE STATUS IS FS1.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(8).
       WORKING-STORAGE SECTION.
       01 FS1 PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           DELETE FILE F1
               ON EXCEPTION DISPLAY "ON EXCEPTION"
               NOT ON EXCEPTION DISPLAY "NOT ON EXCEPTION RAN FS=" FS1
           END-DELETE
           DISPLAY "AFTER DELETE FS=" FS1
           GOBACK.
END PROGRAM PB3237C.
*>--- test
*> id: pb142_retry_conflict_class_ec
*> rules: [GR-14.9.10.4-15, GR-14.9.27.4-24, DOC-A.1-109]
*> accept: [2023]
*> portable: unverified
*>---
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB142RCE.
      *> kb/Work PB142 - the SECOND-ORDER harm of the manufactured retry
      *> status, made observable. ISO 9.1.13.1 keys the exception-name on
      *> the I-O status FIRST DIGIT: '5' -> EC-I-O-RECORD-OPERATION,
      *> '6' -> EC-I-O-FILE-SHARING. A DELETE FILE blocked by another file
      *> connector is a FILE SHARING conflict (9.1.13.9 item 2 = '62'), so
      *> under EVERY RETRY form -- 14.7.9.3 GR4a and that clause's closing
      *> paragraph both land "the appropriate value ... according to the
      *> rules for 9.1.13", and 9.1.13.9 defines NO deadlock value -- the
      *> condition raised is EC-I-O-FILE-SHARING. The compiler used to
      *> manufacture '52' on the SECONDS/FOREVER arm, which raised
      *> EC-I-O-RECORD-OPERATION instead, so a handler keyed on the file
      *> sharing condition silently did not fire. This fixture is that
      *> handler.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-A ASSIGN TO "pb142rce.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS A-ST.
           SELECT F-B ASSIGN TO "pb142rce.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS B-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F-A.
       01 A-REC PIC X(5).
       FD F-B.
       01 B-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 A-ST PIC XX.
       01 B-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F-A
           MOVE "HELLO" TO A-REC
           WRITE A-REC
      *> No RETRY: the baseline that was always right.
           DELETE FILE F-B
               ON EXCEPTION
                   DISPLAY "NONE=" B-ST " " FUNCTION EXCEPTION-STATUS
           END-DELETE
      *> GR1 -- the arm that was always right.
           DELETE FILE F-B RETRY 2 TIMES
               ON EXCEPTION
                   DISPLAY "TIMES=" B-ST " " FUNCTION EXCEPTION-STATUS
           END-DELETE
      *> GR3 -- FOREVER. Was '52'/EC-I-O-RECORD-OPERATION.
           DELETE FILE F-B RETRY FOREVER
               ON EXCEPTION
                   DISPLAY "FOREVER=" B-ST " " FUNCTION EXCEPTION-STATUS
           END-DELETE
      *> GR4a -- a zero arithmetic-expression-2 makes no attempt at all.
           DELETE FILE F-B RETRY FOR 0 SECONDS
               ON EXCEPTION
                   DISPLAY "SEC0=" B-ST " " FUNCTION EXCEPTION-STATUS
           END-DELETE
      *> GR2 -- a positive one is clamped to this implementation's maximum
      *> meaningful value (0), so it MUST agree with the line above. The
      *> pair is the observable form of the A.1 item 166 determination.
           DELETE FILE F-B RETRY FOR 30 SECONDS
               ON EXCEPTION
                   DISPLAY "SEC30=" B-ST " " FUNCTION EXCEPTION-STATUS
           END-DELETE
           CLOSE F-A
           DELETE FILE F-B
           DISPLAY "CLEANUP=" B-ST
           GOBACK.
END PROGRAM PB142RCE.
*>--- test
*> id: pb141_delete_file_ec
*> rules: [GR-14.9.10.4-20]
*> accept: [2023]
*> portable: unverified
*>---
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB141DE.
      *> kb/Work PB141 - ISO 14.9.10.4 GR20 b): with the ON EXCEPTION
      *> phrase written, the enabled level-3 EC-I-O for the status STILL
      *> sets to exist ('41' -> EC-I-O-LOGIC-ERROR, 9.1.13.1); only the
      *> declarative dispatch is suppressed (the phrase is the handler).
      *> The old emitter skipped the whole hook, leaving EXCEPTION-STATUS
      *> stale inside imperative-statement-3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb141de.dat"
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 WS-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           DELETE FILE F
               ON EXCEPTION
                   DISPLAY "EXC=" WS-ST " ES=" FUNCTION EXCEPTION-STATUS
           END-DELETE
           CLOSE F
           GOBACK.
END PROGRAM PB141DE.
*>--- test
*> id: pb143_shared_visibility
*> rules: [GR-14.9.10.4-5]
*> accept: [2002]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB143SV.
      *> kb/Work PB143 - ISO 14.9.10.4 GR5: a successfully deleted record
      *> "has been logically removed from THE PHYSICAL FILE and can no
      *> longer be accessed" - through ANY connector. Two SELECTs to one
      *> ASSIGN target: Q deletes record 1 and
      *> P's read answers '23'; P writes record 3 and Q reads it back; and
      *> the CLOSE order (P first - the order that used to RESURRECT the
      *> deleted record from P's stale private view and DROP the write)
      *> cannot pick a surviving view, because the record store is ONE
      *> per physical file. Expected values derived from GR5 per leg.
      *>
      *> MOVED FROM 85/ TO 2002/ AND RE-DERIVED BY kb/Work PB322. This
      *> golden used to open two connectors with NO sharing specification,
      *> both I-O. 9.1.15's implementor default is now determined (OPEN
      *> I-O is SHARING WITH NO OTHER, docs/CONFORMANCE.md DOC-A.1-77 and
      *> DOC-A.1-131), so Table 19 refuses that pair '61'; the pair that
      *> Table 19 admits is the one both connectors DECLARE, and SHARING
      *> (with the LOCK MODE clause 14.9.27.3 SR8 couples to it) is a
      *> COBOL-2002 clause. At COBOL-85 the second connector's OPEN of
      *> the open file answers 41 (1985 keys 41 to the physical file,
      *> kb/Work PB6161), so no two connectors share it there.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-P ASSIGN TO "pb143sv.dat"
               ORGANIZATION RELATIVE ACCESS RANDOM
               RELATIVE KEY IS P-KEY
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS P-ST.
           SELECT F-Q ASSIGN TO "pb143sv.dat"
               ORGANIZATION RELATIVE ACCESS RANDOM
               RELATIVE KEY IS Q-KEY
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS Q-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F-P.
       01 P-REC PIC X(8).
       FD F-Q.
       01 Q-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 P-KEY PIC 9(4).
       01 Q-KEY PIC 9(4).
       01 P-ST PIC XX.
       01 Q-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F-P
           MOVE 1 TO P-KEY
           MOVE "ALPHA" TO P-REC
           WRITE P-REC
           MOVE 2 TO P-KEY
           MOVE "BETA" TO P-REC
           WRITE P-REC
           CLOSE F-P
           OPEN I-O F-P
           OPEN I-O F-Q
           MOVE 1 TO Q-KEY
           DELETE F-Q RECORD
           DISPLAY "DELQ=" Q-ST
           MOVE 1 TO P-KEY
           READ F-P INVALID KEY CONTINUE END-READ
           DISPLAY "READP23=" P-ST
           MOVE 3 TO P-KEY
           MOVE "GAMMA" TO P-REC
           WRITE P-REC
           DISPLAY "WRP=" P-ST
           MOVE 3 TO Q-KEY
           READ F-Q INVALID KEY CONTINUE END-READ
           DISPLAY "READQ3=" Q-ST " REC=" Q-REC
           CLOSE F-P
           CLOSE F-Q
           OPEN INPUT F-P
           MOVE 1 TO P-KEY
           READ F-P INVALID KEY CONTINUE END-READ
           DISPLAY "DUR1=" P-ST
           MOVE 3 TO P-KEY
           READ F-P INVALID KEY CONTINUE END-READ
           DISPLAY "DUR3=" P-ST " REC=" P-REC
           CLOSE F-P
           GOBACK.
END PROGRAM PB143SV.
*>--- test
*> id: pb142_retry_open_sharing
*> rules: [GR-14.9.10.4-6, GR-14.9.27.4-24, DOC-A.1-109]
*> accept: [2002]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB142ROS.
      *> kb/Work PB142 - the OPEN arm of the RETRY conflict-status class
      *> rule. ISO 14.9.27.4 GR24 routes an OPEN sharing conflict's status
      *> through 14.7.9, whose GR4a and closing paragraph both land "the
      *> appropriate value ... according to the rules for 9.1.13".
      *> 9.1.13.9 item 1 defines that value as '61' and defines NO deadlock
      *> value for a file sharing conflict, so EVERY retry form answers 61.
      *> The compiler used to manufacture '52' (9.1.13.8's RECORD-conflict
      *> deadlock) on the SECONDS/FOREVER arm; nothing in the suite wrote
      *> OPEN with a RETRY phrase, so that arm was silently wrong.
      *>
      *> The OPN35* legs guard the rule's OTHER edge: a status that is not
      *> a conflict at all. 14.7.9.3 GR4 opens "if the I/O operation is
      *> unsuccessful on the first attempt because of a file sharing
      *> conflict condition or a record operation conflict condition", so
      *> an absent file's 35 is the statement's own answer and RETRY must
      *> not touch it. It used to answer 52 as well.
      *>
      *> The DELIBERATE asymmetry -- a RECORD operation conflict under
      *> FOREVER KEEPS 52, because 9.1.13.8 item 2 is a record-conflict
      *> value whose detection conditions the implementor defines (A.1
      *> item 109), where 9.1.13.9 defines none -- is pinned end-to-end by
      *> file_sharing_seq (READD5=52) and file_sharing_mutate (REWQFV=52),
      *> and cell by cell by the unit drift test
      *> CobolFileLockTests.RetryLoop_LandsTheConflictsOwnStatus_ByClass.
      *> Those must STAY GREEN: this fix is class-scoped, not a blanket
      *> removal of 52.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-A ASSIGN TO "pb142ros.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS AUTOMATIC
               FILE STATUS IS A-ST.
           SELECT F-B ASSIGN TO "pb142ros.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS AUTOMATIC
               FILE STATUS IS B-ST.
           SELECT F-M ASSIGN TO "pb142rosm.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS AUTOMATIC
               FILE STATUS IS M-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F-A.
       01 A-REC PIC X(5).
       FD F-B.
       01 B-REC PIC X(5).
       FD F-M.
       01 M-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 A-ST PIC XX.
       01 B-ST PIC XX.
       01 M-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F-A.
           MOVE "HELLO" TO A-REC. WRITE A-REC.
      *> F-A holds the physical file open and Table-19 registered. Every
      *> F-B open below asks for SHARING WITH NO OTHER, which is 9.1.13.9
      *> item 1 sub-case b) -- a conflict that no retry can clear, since
      *> the holder is a connector of this same run unit.
           OPEN INPUT SHARING WITH NO OTHER F-B.
           DISPLAY "OPNNONE=" B-ST.
           OPEN INPUT SHARING WITH NO OTHER RETRY 2 TIMES F-B.
           DISPLAY "OPNTIMES=" B-ST.
           OPEN INPUT SHARING WITH NO OTHER RETRY FOREVER F-B.
           DISPLAY "OPNFOREVER=" B-ST.
           OPEN INPUT SHARING WITH NO OTHER RETRY FOR 0 SECONDS F-B.
           DISPLAY "OPNSEC0=" B-ST.
           OPEN INPUT SHARING WITH NO OTHER RETRY FOR 30 SECONDS F-B.
           DISPLAY "OPNSEC30=" B-ST.
           CLOSE F-A.
      *> The NOT-A-CONFLICT leg: F-M's physical file was never created, so
      *> OPEN INPUT is 35 under every retry form (14.7.9.3 GR4).
           OPEN INPUT F-M. DISPLAY "OPN35NONE=" M-ST.
           OPEN INPUT RETRY 2 TIMES F-M. DISPLAY "OPN35TIMES=" M-ST.
           OPEN INPUT RETRY FOREVER F-M. DISPLAY "OPN35FOREVER=" M-ST.
           OPEN INPUT RETRY FOR 30 SECONDS F-M. DISPLAY "OPN35SEC=" M-ST.
           GOBACK.
END PROGRAM PB142ROS.
*>--- test
*> id: pb242-delete-lock-below-2002
*> rules: [GR-14.9.10.4-7]
*> portable: unverified
*>---
      *> kb/Work PB242 - the 2002 golden pb242_delete_record_lock_release
      *> DELETEs through LOCK MODE IS MANUAL connectors (single and
      *> WITH LOCK ON MULTIPLE RECORDS) that share their file through
      *> the SHARING clause and lock records with READ ... WITH LOCK:
      *> COBOL-2002 introductions (ISO 12.4.5.9, 12.4.5.15), so below
      *> 2002 the entry is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB242GATE85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT D ASSIGN TO "pb242g.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS DK
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS
               FILE STATUS IS DS.
       DATA DIVISION.
       FILE SECTION.
       FD D.
       01 D-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 DK PIC 99.
       01 DS PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN I-O D
           MOVE 1 TO DK
           READ D WITH LOCK
           DELETE D RECORD
           CLOSE D
           STOP RUN.
*>--- test
*> id: delete-record-sequential-org
*> rules: [SR-14.9.10.3-1]
*> portable: unverified
*>---
      *> ISO 14.9.10.3 SR1: "The DELETE RECORD statement shall not be
      *> specified for a file with sequential organization."
      *> This is a HARD error at every edition and strictness -- NOT a
      *> leniency, and deliberately not routed through the COBOL1720
      *> seam. It had no negative fixture at all: COBOL0865 occurred
      *> exactly ONCE in the repository, at its own emit site, so the rule
      *> was enforced and never proved (kb/Work PB144).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB144N5.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "n5.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD S.
       01 S-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN I-O S
           READ S
           DELETE S RECORD
           STOP RUN.
*>--- test
*> id: pb144_indexed_delete_record
*> rules: [SR-14.9.10.3-2, GR-14.9.10.4-1, GR-14.9.10.4-3, GR-14.9.10.4-8, GR-14.9.10.4-9, GR-14.9.10.4-11]
*> accept: [2002]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB144IXD.
      *> kb/Work PB144 - the DELETE RECORD legs no fixture has ever
      *> executed. MEASURED before this was written: 37 fixtures mention
      *> INDEXED and NOT ONE issues a DELETE against one, and both DELETE
      *> unit tests build RELATIVE connectors -- so IndexedConnector.Delete
      *> and KeyedIoEmitter's key-slice emission had never run in the
      *> suite. Every expected value below is derived from the rule named
      *> beside it, not from what the code happens to do.
      *>
      *>   IXDEL00 - 14.9.10.4 GR3: indexed + DYNAMIC access, the record
      *>             identified by the PRIME RECORD KEY is removed -> 00.
      *>   IXGONE  - GR5: after successful execution the record "can no
      *>             longer be accessed" -> a random re-READ gives 23.
      *>   IXAREA* - GR8: "The execution of a DELETE RECORD statement does
      *>             not affect the content of the record area." The area
      *>             is DISPLAYed before AND after, and the two must be
      *>             identical. The probe READS the area rather than
      *>             noting that the code does not write it -- this rule
      *>             is satisfied by omission today, which is exactly why
      *>             nothing had ever contradicted it.
      *>   IXNEXT  - GR9: "The file position indicator is not affected by
      *>             the execution of a DELETE RECORD statement." After a
      *>             READ NEXT positions on K02 and K02 is deleted, the
      *>             next READ NEXT must return K03 -- the FPI survived
      *>             deletion of the record it was on.
      *>   IXIK23  - GR3 last sentence + GR11: a key the file does not
      *>             contain is the invalid key condition -> 23, the
      *>             INVALID KEY imperative RUNS and NOT INVALID KEY is
      *>             skipped (9.1.14).
      *>   IXNIK   - GR11 the other way: a successful delete takes the
      *>             NOT INVALID KEY branch.
      *>   IX43    - GR2: in SEQUENTIAL access the prior statement shall
      *>             have been a successful READ; with none, 43.
      *>   IX49    - GR1: the open mode shall be I-O; INPUT gives 49.
      *>
      *> NOTE: no INVALID KEY phrase appears on a sequential-access DELETE
      *> anywhere below -- 14.9.10.3 SR2 forbids it and COBOL1720 now
      *> enforces that under strict.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-D ASSIGN TO "pb144ixd.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS D-KEY
               FILE STATUS IS D-ST.
           SELECT F-S ASSIGN TO "pb144ixs.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS S-KEY
               FILE STATUS IS S-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F-D.
       01 D-REC.
          05 D-KEY PIC X(3).
          05 D-VAL PIC X(5).
       FD F-S.
       01 S-REC.
          05 S-KEY PIC X(3).
          05 S-VAL PIC X(5).
       WORKING-STORAGE SECTION.
       01 D-ST PIC XX.
       01 S-ST PIC XX.
       01 WS-BEFORE PIC X(8).
       01 WS-AFTER  PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
      *> ---- seed four records through the DYNAMIC connector ----------
           OPEN OUTPUT F-D.
           MOVE "K01" TO D-KEY. MOVE "VAL01" TO D-VAL. WRITE D-REC.
           MOVE "K02" TO D-KEY. MOVE "VAL02" TO D-VAL. WRITE D-REC.
           MOVE "K03" TO D-KEY. MOVE "VAL03" TO D-VAL. WRITE D-REC.
           MOVE "K04" TO D-KEY. MOVE "VAL04" TO D-VAL. WRITE D-REC.
           CLOSE F-D.
      *> ---- GR1: DELETE on a connector open INPUT is 49 --------------
           OPEN INPUT F-D.
           MOVE "K01" TO D-KEY.
           DELETE F-D RECORD. DISPLAY "IX49=" D-ST.
           CLOSE F-D.
      *> ---- GR3 + GR11: a random delete by prime key -----------------
           OPEN I-O F-D.
           MOVE "K01" TO D-KEY.
           DELETE F-D RECORD
               INVALID KEY DISPLAY "IXNIK=WRONG-BRANCH"
               NOT INVALID KEY DISPLAY "IXNIK=NOT-INVALID"
           END-DELETE.
           DISPLAY "IXDEL00=" D-ST.
      *> ---- GR5: the removed record can no longer be accessed --------
           MOVE "K01" TO D-KEY.
           READ F-D. DISPLAY "IXGONE=" D-ST.
      *> ---- GR3 last sentence + GR11: an absent key -> 23 ------------
           MOVE "K99" TO D-KEY.
           DELETE F-D RECORD
               INVALID KEY DISPLAY "IXIKFIRED=YES"
               NOT INVALID KEY DISPLAY "IXIKFIRED=WRONG-BRANCH"
           END-DELETE.
           DISPLAY "IXIK23=" D-ST.
      *> ---- GR8 + GR9 on the SAME delete -----------------------------
      *> Position on K02 with a READ NEXT, capture the record area, then
      *> delete the record the FPI is sitting on.
           MOVE "K02" TO D-KEY.
           START F-D KEY IS EQUAL TO D-KEY. DISPLAY "IXSTART=" D-ST.
           READ F-D NEXT. DISPLAY "IXRDNEXT=" D-ST.
           MOVE D-REC TO WS-BEFORE.
           DELETE F-D RECORD
               INVALID KEY DISPLAY "IXGR8=WRONG-BRANCH"
           END-DELETE.
           MOVE D-REC TO WS-AFTER.
           DISPLAY "IXAREABEF=" WS-BEFORE.
           DISPLAY "IXAREAAFT=" WS-AFTER.
           IF WS-BEFORE = WS-AFTER
               DISPLAY "IXGR8=AREA-UNCHANGED"
           ELSE
               DISPLAY "IXGR8=AREA-CHANGED"
           END-IF.
      *> GR9: the FPI is unaffected, so the next sequential read returns
      *> the record that FOLLOWED the deleted K02 -- namely K03.
           READ F-D NEXT. DISPLAY "IXNEXTST=" D-ST.
           DISPLAY "IXNEXT=" D-KEY.
           CLOSE F-D.
      *> ---- GR2: sequential access with no prior successful READ -----
           OPEN OUTPUT F-S.
           MOVE "S01" TO S-KEY. MOVE "SVAL1" TO S-VAL. WRITE S-REC.
           CLOSE F-S.
           OPEN I-O F-S.
           DELETE F-S RECORD. DISPLAY "IX43=" S-ST.
           CLOSE F-S.
           GOBACK.
END PROGRAM PB144IXD.
*>--- test
*> id: pb140-delete-file-sd
*> rules: [SR-14.9.10.3-3]
*> portable: unverified
*>---
      *> ISO 14.9.10.3 SR3: the file description entry associated with a
      *> DELETE FILE statement shall not be a sort-merge file description
      *> entry; 13.4.6.3 SR3 is the general ban (kb/Work PB140).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB140N3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "s.dat".
       DATA DIVISION.
       FILE SECTION.
       SD S.
       01 SREC PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           DELETE FILE S
           STOP RUN.
