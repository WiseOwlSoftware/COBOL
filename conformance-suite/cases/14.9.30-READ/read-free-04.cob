*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb6488-s2-read-key-2002
*> rules: [SR-14.9.30.3-10]
*> portable: unverified
*>---
*> PB6488 S2: the 2002 counterpart of pb334-read-key-sequential-org, the same program. At --std 2002 the message cites this
*> edition's own clause (checked with cite.py --check in §2002), never the §2023 one.
      *> kb/Work PB334 — ISO 14.9.30.3 SR10: "The KEY phrase may be specified only if ORGANIZATION IS
      *> INDEXED is specified in the file control entry for file-name-1." The rule was enforced on the
      *> KEYED binder arm only, which reaches RELATIVE files, so the diagnostic LOOKED present; the
      *> arm every SEQUENTIAL and LINE SEQUENTIAL file takes never called readKey() at all and the
      *> phrase was parsed and dropped in silence. Edition-invariant: 14.9.30.3 carries no edition
      *> marker on this clause and Annex E lists no change to it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6488S2READKEY2002.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO "pb334nky.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  SQF.
       01  SQ-REC.
           05 SQ-K       PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-ST         PIC XX.
       01  WS-K          PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN INPUT SQF
           MOVE "AAA" TO WS-K
           READ SQF KEY IS WS-K
           END-READ
           CLOSE SQF
           STOP RUN.
*>--- test
*> id: pb337-read-into-strong-record-areas
*> rules: [SR-14.9.30.3-2]
*> portable: unverified
*>---
*> ISO 1989:2023 14.9.30.3 syntax rule 2: "If identifier-1 is a strongly-typed group item, there
*> shall be at most one record area subordinate to the FD for file-name-1.  This record area, if
*> specified, shall be a strongly-typed group item of the same type as identifier-1."
*> This FD has TWO record areas, so the rule's COUNT obligation is broken outright -- COBOL1995.
*> THE COUNT IS A SEPARATE OBLIGATION FROM THE SAME-TYPE ONE, and only the count needs a screen
*> here.  The rule's second sentence is the same predicate over the same pair that 14.9.25.3 SR2
*> applies to this phrase's implicit-move SENDER -- which IS the record area -- and is reported
*> there, COBOL1533 (see pb348-read-into-strong-group).  But that screen inspects only ONE
*> record, FileModel.AreaRecord, so a file whose LARGEST record happened to be a strongly-typed
*> group of the right type passed everything: no diagnostic could see the second area at all.
*> This fixture is the one the same-type screen cannot catch, kept deliberately DISTINCT from its
*> PB348 sibling so that removing either check fails a test.
*> 85 is not listed: TYPEDEF and the STRONG phrase are 2002 introductions, so the 1985 leg is
*> refused by the edition gate (COBOL0900) rather than by syntax rule 2.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB337N3.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SQF ASSIGN TO "pb337n3.dat"
        ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD SQF.
01 F-REC-1 PIC X(4).
01 F-REC-2 PIC X(4).
WORKING-STORAGE SECTION.
01 T1 IS TYPEDEF STRONG.
   05 T1-A PIC X(4).
01 WS-STRONG TYPE T1.
PROCEDURE DIVISION.
MAIN.
    OPEN INPUT SQF
    READ SQF INTO WS-STRONG
        AT END CONTINUE
    END-READ
    CLOSE SQF
    STOP RUN.
*>--- test
*> id: pb348-read-into-strong-group
*> rules: [SR-14.9.30.3-2, GR-14.9.34.4-5]
*> portable: unverified
*>---
*> ISO 1989:2023 14.9.30.4 general rule 4 b) is the SAME SENTENCE as 14.9.34.4 GR5 b): "The current
*> record is moved from the record area to the area specified by identifier-1 according to the rules
*> for the MOVE statement without the CORRESPONDING phrase."  So READ ... INTO a strongly-typed
*> group from an ordinary record area is refused for the same reason its RETURN sibling is
*> (14.9.25.3 SR2 / 8.5.3.3, COBOL1533).
*> This fixture exists because the READ arm and the RETURN arm are DIFFERENT CALL SITES -- and the
*> sequential READ and the keyed READ are two more.  kb/Work PB348 binds all four through one
*> MoveBinder.BindIntoPhrase call so they cannot disagree; this is the assertion that they do not.
*> 85 is not listed: TYPEDEF STRONG is a 2002 introduction.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB348N8.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F-IN ASSIGN TO "pb348n8.dat"
        ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F-IN.
01 F-REC.
   05 F-A PIC X(4).
WORKING-STORAGE SECTION.
01 TA IS TYPEDEF STRONG.
   05 TA-A PIC X(4).
01 WS-RECV TYPE TA.
PROCEDURE DIVISION.
MAIN.
    OPEN INPUT F-IN
    READ F-IN INTO WS-RECV
        AT END CONTINUE
    END-READ
    CLOSE F-IN
    STOP RUN.
*>--- test
*> id: pb331-read-ignoring-with-lock
*> rules: [SR-14.9.30.3-3]
*> portable: unverified
*>---
      *> ISO 14.9.30.3 SR3: "The LOCK phrase shall not be specified in the same READ
      *> statement as the IGNORING LOCK phrase."
      *> !! NOTHING IMPLEMENTED THIS RULE BEFORE kb/Work PB331. The pair was unwritable
      *> only because the grammar had merged 14.9.30.2's TWO printed lock brackets into
      *> one slot - a collapse that ALSO rejected the LEGAL pair IGNORING LOCK WITH NO
      *> LOCK, which 14.9.30.4 GR11 b)/d) distinguish by naming "the NO LOCK phrase" and
      *> "the LOCK phrase" as different phrases. Splitting the brackets is what makes
      *> this file necessary: without the COBOL1818 check the split would have opened
      *> a silent hole. 2002/pb331_read_lock_brackets is its permitted-pair twin.
      *> The rule is edition-invariant, hence all four editions; below 2002 the phrases
      *> additionally draw the COBOL0900 introduction gate.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB331SR3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO "pb331sr3.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD SQF.
       01 SQ-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT SQF.
           READ SQF NEXT RECORD IGNORING LOCK WITH LOCK
               AT END CONTINUE
           END-READ.
           CLOSE SQF.
           STOP RUN.
*>--- test
*> id: pb331_read_lock_brackets
*> rules: [SR-14.9.30.3-3, SR-14.9.30.3-10, SR-14.9.30.3-11, SR-14.9.30.3-12, FMT-14.9.30.2]
*> accept: [2002]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB331LKB.
      *> !! THE PRINTED READ FORMATS, WRITTEN AS THE STANDARD PRINTS THEM (kb/Work PB331).
      *> ISO 14.9.30.2 (PDF page 722, RENDERED) gives the READ lock options as TWO
      *> INDEPENDENT PLAIN BRACKETS followed by the KEY phrase:
      *>     [ ADVANCING ON LOCK | IGNORING LOCK | retry-phrase ]
      *>     [ WITH LOCK | WITH NO LOCK ]
      *>     [ KEY IS { data-name-1 | record-key-name-1 } ]      (Format 2 only)
      *> 5.2.1: "The words, phrases, clauses, punctuation, and operands in each general
      *> format shall be written in the compilation group in the sequence given in the
      *> general format", so this order is the CONFORMING one. Every READ below was a
      *> syntax error until PB331: the grammar had the KEY slot BEFORE the lock phrases.
      *> 5.2.6.1 makes a series of brackets "a unique combination of possibilities", so
      *> S1 legally selects from BOTH brackets at once; 5.2.6.2 makes each bracket at
      *> most one alternative (negative/pb331-read-two-from-one-lock-bracket).
      *> 5.2.3: ON is NOT underlined in ADVANCING ON LOCK on page 722, so S2's spelling
      *> without it is conforming too.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "pb331lkb-ix.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS IX-KEY
               LOCK MODE IS MANUAL
               FILE STATUS IS IX-ST.
           SELECT SQF ASSIGN TO "pb331lkb-sq.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               LOCK MODE IS MANUAL
               FILE STATUS IS SQ-ST.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 IX-KEY  PIC X(4).
          05 IX-DATA PIC X(5).
       FD SQF.
       01 SQ-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 IX-ST PIC XX.
       01 SQ-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT IXF.
           MOVE "K001" TO IX-KEY. MOVE "ALPHA" TO IX-DATA. WRITE IX-REC.
           MOVE "K002" TO IX-KEY. MOVE "BRAVO" TO IX-DATA. WRITE IX-REC.
           CLOSE IXF.
           OPEN I-O IXF.
      *> R1 - the retention bracket THEN the KEY phrase (the printed order).
           MOVE "K001" TO IX-KEY.
           READ IXF RECORD WITH NO LOCK KEY IS IX-KEY
               INVALID KEY DISPLAY "R1=INVALID|" IX-ST
               NOT INVALID KEY DISPLAY "R1=" IX-DATA "|" IX-ST
           END-READ.
      *> R2 - the contention bracket (IGNORING LOCK) THEN the KEY phrase.
           MOVE "K002" TO IX-KEY.
           READ IXF RECORD IGNORING LOCK KEY IS IX-KEY
               INVALID KEY DISPLAY "R2=INVALID|" IX-ST
               NOT INVALID KEY DISPLAY "R2=" IX-DATA "|" IX-ST
           END-READ.
      *> R3 - the retry-phrase alternative of the SAME bracket, THEN the KEY phrase,
      *> on a key that is not in the file: 9.1.13.5 makes that the invalid key
      *> condition with I-O status '23'.
           MOVE "K009" TO IX-KEY.
           READ IXF RECORD RETRY 3 TIMES KEY IS IX-KEY
               INVALID KEY DISPLAY "R3=INVALID|" IX-ST
               NOT INVALID KEY DISPLAY "R3=" IX-DATA "|" IX-ST
           END-READ.
           CLOSE IXF.
           OPEN OUTPUT SQF.
           MOVE "AAAA" TO SQ-REC. WRITE SQ-REC.
           MOVE "BBBB" TO SQ-REC. WRITE SQ-REC.
           MOVE "CCCC" TO SQ-REC. WRITE SQ-REC.
           CLOSE SQF.
           OPEN INPUT SQF.
      *> S1 - ONE alternative from EACH bracket. 14.9.30.3 SR3 forbids IGNORING LOCK
      *> with "the LOCK phrase"; 14.9.30.4 GR11 b)/d) name "the NO LOCK phrase" and
      *> "the LOCK phrase" as DIFFERENT phrases, so this pair is legal.
           READ SQF NEXT RECORD IGNORING LOCK WITH NO LOCK
               AT END DISPLAY "S1=EOF|" SQ-ST
               NOT AT END DISPLAY "S1=" SQ-REC "|" SQ-ST
           END-READ.
      *> S2 - ADVANCING LOCK, the optional word ON omitted (5.2.3).
           READ SQF NEXT RECORD ADVANCING LOCK
               AT END DISPLAY "S2=EOF|" SQ-ST
               NOT AT END DISPLAY "S2=" SQ-REC "|" SQ-ST
           END-READ.
           CLOSE SQF.
           GOBACK.
END PROGRAM PB331LKB.
*>--- test
*> id: read-auto-with-lock
*> rules: [SR-14.9.30.3-4]
*> portable: unverified
*>---
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGSR4.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "f.dat" ORGANIZATION IS RELATIVE
        ACCESS MODE IS RANDOM RELATIVE KEY IS K
        LOCK MODE IS AUTOMATIC.
DATA DIVISION.
FILE SECTION.
FD F.
01 R PIC X(8).
WORKING-STORAGE SECTION.
01 K PIC 9(4).
PROCEDURE DIVISION.
MAIN.
    MOVE 1 TO K.
    READ F WITH LOCK.
    STOP RUN.
*>--- test
*> id: apply-commit-read-lock
*> rules: [SR-14.9.30.3-5]
*> portable: unverified
*>---
*> THE WITNESS FOR SR-14.9.30.3-5.
*> THE RULE (ISO 14.9.30.3 SR5, inside the format-1 sublist): "If file-name-1 is subject to an APPLY COMMIT
*> clause, none of the phrases IGNORING LOCK, WITH LOCK, or WITH NO LOCK shall be specified."
*> SINCE kb/Work PB3338 THE ANTECEDENT IS REACHABLE: the APPLY COMMIT clause (Annex A.4.3 item 2) is accepted for
*> a RELATIVE or INDEXED file, so this program, written in the rule's OWN forbidden shape over a RELATIVE file, is
*> refused by the rule itself (COBOL2974, DataBinder.ScreenApplyCommitSubject) in the strict lane and under
*> --permissive alike (ApplyCommitSubjectRuleTests). Until PB3338 the row was recorded CONFORMS as vacuously
*> satisfied (kb/Work PB371, owner 2026-09-02) and this fixture pinned the clause's decline. The file here is
*> RELATIVE; the rule is the same for a SEQUENTIAL file, which APPLY COMMIT admits too (kb/Work PB3340).
*> NOT to be confused with the neighbouring SR-14.9.30.3-4, whose antecedent is "If automatic locking has
*> been specified for file-name-1" - a LOCK MODE condition with live content of its own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. APCREADL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "apcreadl.dat"
               ORGANIZATION IS RELATIVE.
       I-O-CONTROL.
           APPLY COMMIT ON F.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(10).
       PROCEDURE DIVISION.
           OPEN INPUT F.
           READ F WITH LOCK
               AT END CONTINUE
           END-READ.
           CLOSE F.
           STOP RUN.
*>--- test
*> id: read-phrase-random-access
*> rules: [SR-14.9.30.3-6]
*> portable: unverified
*>---
      *> ISO 14.9.30.3 SR6: "None of the phrases ADVANCING, AT END, NEXT,
      *> NOT AT END, or PREVIOUS shall be specified if ACCESS MODE RANDOM
      *> is specified in the file control entry for file-name-1."
      *> Tolerated (warning, bind unchanged) under --permissive -- the
      *> CCVS-85 corpus is lenient about phrase placement, and a phrase
      *> that cannot fire ('1x' on a random read) is simply dead in the
      *> emitter's status-first branches (kb/Work PB144).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB144N4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT X ASSIGN TO "n4.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS X-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD X.
       01 X-R.
          05 X-KEY PIC X(3).
          05 X-VAL PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT X
           MOVE "K01" TO X-KEY
           READ X NEXT
               AT END CONTINUE
           END-READ
           STOP RUN.
*>--- test
*> id: pb334-read-previous-line-sequential
*> rules: [SR-14.9.30.3-7, GR-14.9.30.4-19]
*> portable: unverified
*>---
      *> kb/Work PB334 — ISO 14.9.30.3 SR7: "The phrase PREVIOUS shall not be specified if FILE
      *> ORGANIZATION LINE SEQUENTIAL is specified in the file control entry for file-name-1."
      *> SR7 had NO ENFORCEMENT ANYWHERE, and could not have had one: the rule pairs an organization
      *> with a read DIRECTION, and the direction did not exist below the parse tree on the one binder
      *> arm every LINE SEQUENTIAL file takes. The phrase was discarded and the read ran FORWARD.
      *> Not listed at 85: LINE SEQUENTIAL is not a COBOL-85 organization, so the 85 rejection is a
      *> different diagnostic about the file control entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB334NLS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LSF ASSIGN TO "pb334nls.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  LSF.
       01  LS-REC        PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-ST         PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN INPUT LSF
           READ LSF PREVIOUS RECORD
               AT END CONTINUE
           END-READ
           CLOSE LSF
           STOP RUN.
*>--- test
*> id: pb340_advancing_on_lock_indexed
*> rules: [SR-14.9.30.3-9, GR-14.9.30.4-19, GR-14.9.30.4-22]
*> accept: [2002]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB340ADX.
      *> !! THE INDEXED TWIN OF pb340_advancing_on_lock_relative (kb/Work PB340).
      *> ISO 14.9.30.4 GR22 is a FORMAT-1 rule - ADVANCING ON LOCK appears only
      *> in the Format-1 general format (14.9.30.2) and 14.9.30.3 SR6 bars it
      *> under ACCESS MODE RANDOM - so it reaches every organization that can be
      *> read sequentially. The skip-scan lived only inside the sequential-
      *> ORGANIZATION arm of the governed read, so an indexed READ NEXT
      *> ADVANCING ON LOCK answered '51', the one status GR22 rules out: "A
      *> record operation conflict condition does not exist."
      *> Only rule d) of GR21's indexed selection is relied on here - "If the
      *> previous operation on the file was a successful OPEN or START statement"
      *> - so each PREVIOUS read below is re-anchored by its own START.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-SEED ASSIGN TO "pb340adx.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS SEED-KEY
               FILE STATUS IS SEED-ST.
           SELECT F-A ASSIGN TO "pb340adx.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS A-KEY
               FILE STATUS IS A-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT F-B ASSIGN TO "pb340adx.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS B-KEY
               FILE STATUS IS B-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT F-C ASSIGN TO "pb340adx.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS C-KEY
               FILE STATUS IS C-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT F-D ASSIGN TO "pb340adx.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS D-KEY
               FILE STATUS IS D-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT F-E ASSIGN TO "pb340adx.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS E-KEY
               FILE STATUS IS E-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT F-F ASSIGN TO "pb340adx.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS F-KEY
               FILE STATUS IS F-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
       DATA DIVISION.
       FILE SECTION.
       FD F-SEED.
       01 SEED-REC.
          05 SEED-KEY  PIC X(4).
          05 SEED-DATA PIC X(5).
       FD F-A.
       01 A-REC.
          05 A-KEY  PIC X(4).
          05 A-DATA PIC X(5).
       FD F-B.
       01 B-REC.
          05 B-KEY  PIC X(4).
          05 B-DATA PIC X(5).
       FD F-C.
       01 C-REC.
          05 C-KEY  PIC X(4).
          05 C-DATA PIC X(5).
       FD F-D.
       01 D-REC.
          05 D-KEY  PIC X(4).
          05 D-DATA PIC X(5).
       FD F-E.
       01 E-REC.
          05 E-KEY  PIC X(4).
          05 E-DATA PIC X(5).
       FD F-F.
       01 F-REC.
          05 F-KEY  PIC X(4).
          05 F-DATA PIC X(5).
       WORKING-STORAGE SECTION.
       01 SEED-ST  PIC XX.
       01 A-ST     PIC XX.
       01 B-ST     PIC XX.
       01 C-ST     PIC XX.
       01 D-ST     PIC XX.
       01 E-ST     PIC XX.
       01 F-ST     PIC XX.
       PROCEDURE DIVISION.
       MAIN.
      *> Seed K001..K003 through an ordinary (non-sharing) connector.
           OPEN OUTPUT F-SEED.
           MOVE "K001" TO SEED-KEY. MOVE "ALPHA" TO SEED-DATA.
           WRITE SEED-REC.
           MOVE "K002" TO SEED-KEY. MOVE "BRAVO" TO SEED-DATA.
           WRITE SEED-REC.
           MOVE "K003" TO SEED-KEY. MOVE "CHARL" TO SEED-DATA.
           WRITE SEED-REC.
           CLOSE F-SEED.
           OPEN I-O F-A. OPEN I-O F-B. OPEN I-O F-C.
           OPEN I-O F-D. OPEN I-O F-E. OPEN I-O F-F.
      *> T1 - A and C take K001 and K002 WITH LOCK (GR11 d): under manual
      *> locking the lock is set only when the LOCK phrase is written).
           MOVE "K001" TO A-KEY. READ F-A WITH LOCK. DISPLAY "T1A=" A-ST.
           MOVE "K002" TO C-KEY. READ F-C WITH LOCK. DISPLAY "T1C=" C-ST.
      *> T2 - THE CONTROL. Without ADVANCING, K001's lock is the GR9 record
      *> operation conflict and GR10 b) puts '51' in the I-O status.
           READ F-D NEXT
               AT END DISPLAY "T2=EOF|" D-ST
               NOT AT END DISPLAY "T2=" D-DATA "|" D-ST
           END-READ.
           DISPLAY "T2ST=" D-ST.
      *> T3 - GR22 with the skip REPEATED: K001 and K002 are both locked by
      *> another connector, so both are read-and-discarded and K003 is the
      *> record made available. Neither NEXT nor AT END is written, so SR9's
      *> ADVANCING term is what makes this Format 1 at all.
           READ F-B ADVANCING ON LOCK.
           DISPLAY "T3=" B-KEY "/" B-DATA "|" B-ST.
      *> T4A - PREVIOUS after a START (GR21 d) 2): the first existing record
      *> whose key of reference value is less than or equal to K003 is K003
      *> itself, and nothing holds its lock yet.
           MOVE "K003" TO F-KEY.
           START F-F KEY IS EQUAL TO F-KEY. DISPLAY "T4START=" F-ST.
           READ F-F PREVIOUS ADVANCING ON LOCK
               AT END DISPLAY "T4A=EOF|" F-ST
               NOT AT END DISPLAY "T4A=" F-DATA "|" F-ST
           END-READ.
      *> T4B - the BEGINNING-OF-FILE tail of GR22. Re-anchored by a START to
      *> K001, the PREVIOUS read selects K001, finds it locked, discards it and
      *> repeats - and "the beginning of file is encountered", which GR22 sends
      *> to General rule 24: I-O status '10' and the AT END imperative.
           MOVE "K001" TO F-KEY.
           START F-F KEY IS EQUAL TO F-KEY. DISPLAY "T4BSTART=" F-ST.
           READ F-F PREVIOUS ADVANCING ON LOCK
               AT END DISPLAY "T4B=EOF|" F-ST
               NOT AT END DISPLAY "T4B=" F-DATA "|" F-ST
           END-READ.
      *> T5 - the END-OF-FILE tail. D takes K003 WITH LOCK, so every record is
      *> now locked by another connector and E's skip-scan runs off the end.
           MOVE "K003" TO D-KEY. READ F-D WITH LOCK. DISPLAY "T5D=" D-ST.
           READ F-E NEXT ADVANCING ON LOCK
               AT END DISPLAY "T5=EOF|" E-ST
               NOT AT END DISPLAY "T5=" E-DATA "|" E-ST
           END-READ.
           CLOSE F-A. CLOSE F-B. CLOSE F-C.
           CLOSE F-D. CLOSE F-E. CLOSE F-F.
           GOBACK.
END PROGRAM PB340ADX.
*>--- test
*> id: pb340_advancing_on_lock_relative
*> rules: [SR-14.9.30.3-9, GR-14.9.30.4-19, GR-14.9.30.4-22]
*> accept: [2002]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB340ADR.
      *> !! ADVANCING ON LOCK IS A FORMAT-1 RULE, NOT A SEQUENTIAL-ORGANIZATION
      *> ONE (kb/Work PB340). ISO 14.9.30.4 GR22: "If the ADVANCING ON LOCK
      *> phrase is specified on the READ statement of a file open for file
      *> sharing and the record to be made available is locked by another file
      *> connector, the result of this READ statement is as if the locked record
      *> were read and then the same READ statement were executed. If the record
      *> to be made available is locked by another file connector, this action is
      *> repeated until either an unlocked record is read or the end of the file
      *> is encountered if NEXT is specified or implied, or the beginning of file
      *> is encountered if PREVIOUS is specified. A record operation conflict
      *> condition does not exist."
      *> The phrase appears in the Format-1 general format only (14.9.30.2) and
      *> 14.9.30.3 SR6 bars it under ACCESS MODE RANDOM, so it is available to
      *> EVERY organization read sequentially - here RELATIVE, ACCESS DYNAMIC.
      *> The skip-scan loop used to live only inside the sequential-organization
      *> arm of the governed read, so every READ below answered '51' - precisely
      *> the status GR22 says cannot arise.
      *> 14.9.30.3 SR9 is exercised by T3: "If neither the NEXT phrase nor the
      *> PREVIOUS phrase is specified and ACCESS MODE DYNAMIC is specified in the
      *> file control entry for file-name-1, the NEXT phrase is implied if any of
      *> the following phrases is specified: ADVANCING, AT END, or NOT AT END."
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-SEED ASSIGN TO "pb340adr.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS SEED-KEY
               FILE STATUS IS SEED-ST.
           SELECT F-A ASSIGN TO "pb340adr.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS A-KEY
               FILE STATUS IS A-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT F-B ASSIGN TO "pb340adr.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS B-KEY
               FILE STATUS IS B-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT F-C ASSIGN TO "pb340adr.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS C-KEY
               FILE STATUS IS C-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT F-D ASSIGN TO "pb340adr.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS D-KEY
               FILE STATUS IS D-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT F-E ASSIGN TO "pb340adr.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS E-KEY
               FILE STATUS IS E-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT F-F ASSIGN TO "pb340adr.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS F-KEY
               FILE STATUS IS F-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
       DATA DIVISION.
       FILE SECTION.
       FD F-SEED.
       01 SEED-REC PIC X(5).
       FD F-A.
       01 A-REC PIC X(5).
       FD F-B.
       01 B-REC PIC X(5).
       FD F-C.
       01 C-REC PIC X(5).
       FD F-D.
       01 D-REC PIC X(5).
       FD F-E.
       01 E-REC PIC X(5).
       FD F-F.
       01 F-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 SEED-KEY PIC 9(4).
       01 A-KEY    PIC 9(4).
       01 B-KEY    PIC 9(4).
       01 C-KEY    PIC 9(4).
       01 D-KEY    PIC 9(4).
       01 E-KEY    PIC 9(4).
       01 F-KEY    PIC 9(4).
       01 SEED-ST  PIC XX.
       01 A-ST     PIC XX.
       01 B-ST     PIC XX.
       01 C-ST     PIC XX.
       01 D-ST     PIC XX.
       01 E-ST     PIC XX.
       01 F-ST     PIC XX.
       PROCEDURE DIVISION.
       MAIN.
      *> Seed RRN 1..3 through an ordinary (non-sharing) connector.
           OPEN OUTPUT F-SEED.
           MOVE 1 TO SEED-KEY. MOVE "ALPHA" TO SEED-REC. WRITE SEED-REC.
           MOVE 2 TO SEED-KEY. MOVE "BRAVO" TO SEED-REC. WRITE SEED-REC.
           MOVE 3 TO SEED-KEY. MOVE "CHARL" TO SEED-REC. WRITE SEED-REC.
           CLOSE F-SEED.
           OPEN I-O F-A. OPEN I-O F-B. OPEN I-O F-C.
           OPEN I-O F-D. OPEN I-O F-E. OPEN I-O F-F.
      *> T1 - A and C take RRN 1 and RRN 2 WITH LOCK. 14.9.30.4 GR11 d): under
      *> manual locking the lock is set only when the LOCK phrase is written.
           MOVE 1 TO A-KEY. READ F-A WITH LOCK. DISPLAY "T1A=" A-ST.
           MOVE 2 TO C-KEY. READ F-C WITH LOCK. DISPLAY "T1C=" C-ST.
      *> T2 - THE CONTROL. Without ADVANCING, RRN 1's lock is the GR9 record
      *> operation conflict and GR10 b) puts '51' in the I-O status.
           READ F-D NEXT
               AT END DISPLAY "T2=EOF|" D-ST
               NOT AT END DISPLAY "T2=" D-REC "|" D-ST
           END-READ.
           DISPLAY "T2ST=" D-ST.
      *> T3 - GR22 with the skip REPEATED: RRN 1 and RRN 2 are both locked by
      *> another connector, so both are read-and-discarded and RRN 3 is the
      *> record made available, with a successful status and no conflict.
      *> Neither NEXT nor AT END is written, so SR9's ADVANCING term is what
      *> makes this Format 1 at all.
           READ F-B ADVANCING ON LOCK.
           DISPLAY "T3=" B-REC "|" B-ST.
      *> GR25 - "the execution of a READ statement moves the relative record
      *> number of the record made available to the relative key data item".
           DISPLAY "T3KEY=" B-KEY.
      *> T4 - the PREVIOUS direction. GR21 b): after a successful START the first
      *> existing record selected is made available "regardless of whether NEXT or
      *> PREVIOUS is specified", so the first READ PREVIOUS delivers RRN 3 itself
      *> (unlocked so far); the second walks back over the two locked records and
      *> reaches the BEGINNING of file, which GR22 sends to General rule 24 - the
      *> at end condition, I-O status '10'.
           MOVE 3 TO F-KEY.
           START F-F KEY IS EQUAL TO F-KEY. DISPLAY "T4START=" F-ST.
           READ F-F PREVIOUS ADVANCING ON LOCK
               AT END DISPLAY "T4A=EOF|" F-ST
               NOT AT END DISPLAY "T4A=" F-REC "|" F-ST
           END-READ.
           READ F-F PREVIOUS ADVANCING ON LOCK
               AT END DISPLAY "T4B=EOF|" F-ST
               NOT AT END DISPLAY "T4B=" F-REC "|" F-ST
           END-READ.
      *> T5 - the NEXT tail. D takes RRN 3 WITH LOCK, so every record in the file
      *> is now locked by another connector; E's skip-scan reaches the end of the
      *> file and GR22 hands it to GR24 - status '10' and the AT END imperative.
           MOVE 3 TO D-KEY. READ F-D WITH LOCK. DISPLAY "T5D=" D-ST.
           READ F-E NEXT ADVANCING ON LOCK
               AT END DISPLAY "T5=EOF|" E-ST
               NOT AT END DISPLAY "T5=" E-REC "|" E-ST
           END-READ.
           CLOSE F-A. CLOSE F-B. CLOSE F-C.
           CLOSE F-D. CLOSE F-E. CLOSE F-F.
           GOBACK.
END PROGRAM PB340ADR.
