*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb2728-read-file-unprinted
*> rules: [FMT-14.9.30.2]
*> portable: unverified
*>---
*> ISO 1989:2023 14.9.30.2 - BOTH printed READ formats begin `READ file-name-1`; neither
*> prints a FILE word before the file-name, and no earlier edition did either.
*>   cite.py --check 14.9.30.2 "file-name-1 RECORD" -> OK (Format 1 and Format 2)
*>   cite.py --check 5.2.1 "shall be written in the compilation group in the sequence
*>     given in the general format" -> OK
*> The `{ record-name-1 | FILE file-name-1 }` choice is WRITE's (14.9.51.2) and REWRITE's (14.9.35.2) alone (Annex
*> A.4.13, supported: kb/Work PB5579, pb5579_write_file_sequential / pb5579_rewrite_file). readStatement carried a copy
*> of that two-arm head that nothing refused, so this program compiled clean at every --std and RAN as a plain READ
*> (kb/Work PB2728). FILE is a reserved word and never a file-name, so with the arm gone the parser
*> stops at it. The legal spelling is `READ F-IO INTO WS-IN`.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB2728RF.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F-IN ASSIGN TO "pb2728rf.dat"
        ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F-IN.
01 F-REC PIC X(20).
PROCEDURE DIVISION.
MAIN.
    OPEN INPUT F-IN.
    READ FILE F-IN RECORD
        AT END DISPLAY "EOF"
    END-READ.
    CLOSE F-IN.
    STOP RUN.
*>--- test
*> id: pb331-read-key-before-lock
*> rules: [FMT-14.9.30.2]
*> portable: unverified
*>---
      *> ISO 5.2.1: "The words, phrases, clauses, punctuation, and operands in each
      *> general format shall be written in the compilation group in the sequence given
      *> in the general format, unless otherwise specified by the rules of that format."
      *> 14.9.30.2 Format 2 (PDF page 722, RENDERED) prints the KEY phrase AFTER both
      *> lock brackets. The spelling below inverts them, and no rule of that format
      *> licenses the reversal - only 5.2.6.4 choice indicators free an order, and the
      *> lock brackets carry none (figure_geometry.py 722: plain stems at y=507.57 and
      *> y=547.48; contrast the INVALID KEY group at y=634.55, flagged CHOICE
      *> INDICATORS). It is the exact spelling the pre-PB331 grammar accepted while
      *> REJECTING the printed one, so this file is the guard on that swap.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB331KYF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "pb331kyf.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS IX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 IX-KEY  PIC X(4).
          05 IX-DATA PIC X(5).
       PROCEDURE DIVISION.
       MAIN.
           OPEN I-O IXF.
           MOVE "K001" TO IX-KEY.
           READ IXF RECORD KEY IS IX-KEY WITH NO LOCK
               INVALID KEY CONTINUE
           END-READ.
           CLOSE IXF.
           STOP RUN.
*>--- test
*> id: pb331-read-record-word-twice
*> rules: [FMT-14.9.30.2]
*> portable: unverified
*>---
      *> ISO 14.9.30.2 Format 1 (PDF page 722, RENDERED) prints the optional word
      *> RECORD exactly ONCE - `READ file-name-1 { NEXT | PREVIOUS } RECORD [ INTO
      *> identifier-1 ]` - and 5.2.1 admits only the sequence the general format gives.
      *> 5.2.3 makes a non-underlined word one that "may be specified" or omitted, not
      *> one that may be repeated.
      *> It compiled until kb/Work PB331 because the one optional word was written in
      *> TWO grammar places: `readDirection : (NEXT|PREVIOUS) RECORD?` and the
      *> statement's own `RECORD?`. Neither spelling alone is wrong; having both is,
      *> and no test could see it because both single-RECORD spellings still parse.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB331RR2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO "pb331rr2.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD SQF.
       01 SQ-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT SQF.
           READ SQF NEXT RECORD RECORD
               AT END CONTINUE
           END-READ.
           CLOSE SQF.
           STOP RUN.
*>--- test
*> id: pb331-read-two-from-one-lock-bracket
*> rules: [FMT-14.9.30.2]
*> portable: unverified
*>---
      *> ISO 5.2.6.2: brackets "enclosing a portion of a general format indicate that
      *> the syntax element contained within the brackets or ONE OF THE ALTERNATIVES
      *> contained within the brackets may be explicitly specified". 14.9.30.2 Format 1
      *> puts ADVANCING ON LOCK, IGNORING LOCK and retry-phrase in ONE such bracket
      *> (figure_geometry.py 722: y=280.90 h=48.79 over three stacked alternatives, and
      *> the stems are PLAIN - no 5.2.6.4 choice indicators), so at most one of the
      *> three may be written. The READ below writes two of them (ADVANCING ON LOCK and
      *> IGNORING LOCK); pb4132-read-retry-after-advancing-on-lock writes the
      *> retry-phrase as the second.
      *> Until kb/Work PB331 this compiled: the grammar offered the three as free
      *> independent optionals, which is the same defect as the over-rejection of the
      *> legal pair in 2002/pb331_read_lock_brackets, read from the other side.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB331TFB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO "pb331tfb.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD SQF.
       01 SQ-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT SQF.
           READ SQF NEXT RECORD ADVANCING ON LOCK
               IGNORING LOCK
               AT END CONTINUE
           END-READ.
           CLOSE SQF.
           STOP RUN.
*>--- test
*> id: pb331-rewrite-ignoring-lock
*> rules: [FMT-14.9.30.2]
*> portable: unverified
*>---
      *> ISO 14.9.35.2 (PDF page 740, RENDERED) gives the REWRITE statement
      *> [ retry-phrase ] and [ WITH LOCK | WITH NO LOCK ] and no IGNORING LOCK
      *> alternative; 5.2.1 admits only what the general format prints. Its WRITE twin
      *> is negative/pb331-write-ignoring-lock. Both were accepted until kb/Work PB331,
      *> because the merged record-lock grammar rule they share with READ carried
      *> READ's IGNORING LOCK into statements that never print it.
      *> ⚠ THE EXPECTED CODE MOVED COBOL0001 → COBOL0307 WITH kb/Work PB428, AND THE OLD ONE WAS AN
      *> ARTEFACT. Until then the grammar carried a non-ISO `inlineMethodInvocationStatement :
      *> dataReference LPAREN argumentList? RPAREN` as a STATEMENT alternative, so after the WRITE/REWRITE
      *> statement the parser still had a viable alternative beginning with a bare word: at --std 2023 it
      *> consumed IGNORING as a data reference and failed one token later on LOCK, and below 2023 its
      *> {is2023()}? predicate failed MID-ALTERNATIVE and produced a no-viable-alternative COBOL0001. The
      *> rule is deleted (§2023:14.9's roster has no such statement), so the parser says the true thing at
      *> every edition, positioned on IGNORING itself. ⚠ IT MOVED AGAIN, COBOL0307 → COBOL2269, WITH kb/Work
      *> PB906: "A period may be missing" was a guess about punctuation, false here (IGNORING is a legal
      *> paragraph-name, so `. IGNORING` parses, but no paragraph header takes the LOCK after it); the
      *> statement ENDS before a phrase no format of REWRITE prints there (§2023:5.2.1). The rule this fixture
      *> exists for is unchanged and still enforced; only the parse-error code it pins moved.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB331RIG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RLF ASSIGN TO "pb331rig.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RL-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD RLF.
       01 RL-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 RL-KEY PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN I-O RLF.
           MOVE 1 TO RL-KEY.
           MOVE "AAAA" TO RL-REC.
           REWRITE RL-REC IGNORING LOCK
               INVALID KEY CONTINUE
           END-REWRITE.
           CLOSE RLF.
           STOP RUN.
*>--- test
*> id: pb331-write-ignoring-lock
*> rules: [FMT-14.9.30.2]
*> portable: unverified
*>---
      *> ISO 14.9.51.2 (PDF pages 815/816, RENDERED) gives the WRITE statement exactly
      *> two lock-related brackets - [ retry-phrase ] and [ WITH LOCK | WITH NO LOCK ] -
      *> in BOTH formats. There is no IGNORING LOCK alternative anywhere in WRITE, and
      *> 5.2.1 admits only what the general format prints.
      *> It was accepted until kb/Work PB331 because WRITE and REWRITE shared READ's
      *> merged record-lock rule, which carried READ's IGNORING LOCK with it. The
      *> REWRITE twin is negative/pb331-rewrite-ignoring-lock (14.9.35.2, page 740).
      *> ⚠ THE EXPECTED CODE MOVED COBOL0001 → COBOL0307 WITH kb/Work PB428, AND THE OLD ONE WAS AN
      *> ARTEFACT. Until then the grammar carried a non-ISO `inlineMethodInvocationStatement :
      *> dataReference LPAREN argumentList? RPAREN` as a STATEMENT alternative, so after the WRITE/REWRITE
      *> statement the parser still had a viable alternative beginning with a bare word: at --std 2023 it
      *> consumed IGNORING as a data reference and failed one token later on LOCK, and below 2023 its
      *> {is2023()}? predicate failed MID-ALTERNATIVE and produced a no-viable-alternative COBOL0001. The
      *> rule is deleted (§2023:14.9's roster has no such statement), so the parser says the true thing at
      *> every edition, positioned on IGNORING itself. ⚠ IT MOVED AGAIN, COBOL0307 → COBOL2269, WITH kb/Work
      *> PB906: "A period may be missing" was a guess about punctuation, false here (IGNORING is a legal
      *> paragraph-name, so `. IGNORING` parses, but no paragraph header takes the LOCK after it); the
      *> statement ENDS before a phrase no format of WRITE prints there (§2023:5.2.1). The rule this fixture
      *> exists for is unchanged and still enforced; only the parse-error code it pins moved.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB331WIG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO "pb331wig.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD SQF.
       01 SQ-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT SQF.
           MOVE "AAAA" TO SQ-REC.
           WRITE SQ-REC IGNORING LOCK.
           CLOSE SQF.
           STOP RUN.
*>--- test
*> id: pb4132-read-retry-after-advancing-on-lock
*> rules: [FMT-14.9.30.2, SR-8.3.2.1-1]
*> portable: unverified
*>---
      *> kb/Work PB4132, the third member of pb331-read-two-from-one-lock-bracket.
      *> ISO 5.2.6.2: brackets "enclosing a portion of a general format indicate that
      *> the syntax element contained within the brackets or one of the alternatives
      *> contained within the brackets may be explicitly specified" (cite.py --check
      *> 5.2.6.2 -> OK). 14.9.30.2 Format 1 puts ADVANCING ON LOCK, IGNORING LOCK and
      *> retry-phrase in ONE such bracket, so at most one of the three may be
      *> written. The READ below writes ADVANCING ON LOCK and then a retry-phrase:
      *> the READ ends before RETRY, and no general format of READ prints it there,
      *> so the READ's own refusal names it (COBOL2269).
      *> RETRY is reserved from 2002 (ISO 8.9), so there it is that keyword, and ISO
      *> 8.3.2.1 1) "Reserved words shall not be used as user-defined words or
      *> system-names" (cite.py --check 8.3.2.1 -> OK) is not what the source
      *> breaks: no user-defined word can stand after the complete READ either. It
      *> used to draw COBOL0901, which the syntax-error listener wrote over every
      *> report on a reservation-gated word. 85, where 8.9 leaves RETRY a
      *> user-defined word, is not listed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4132RT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO "pb4132rt.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD SQF.
       01 SQ-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT SQF.
           READ SQF NEXT RECORD ADVANCING ON LOCK
               RETRY 3 TIMES
               AT END CONTINUE
           END-READ.
           CLOSE SQF.
           STOP RUN.
*>--- test
*> id: pb338_random_read_conflict_position
*> rules: [GR-14.9.30.4-10]
*> accept: [2002, 2023]
*> portable: unverified
*> main: yes
*>---
      *> ISO §2023:14.9.30.4 GR10 a) and d) on the FORMAT-2 (random) READ —
      *> "If the record operation conflict condition exists as a result
      *> of the READ statement: a) The file position indicator is
      *> unchanged. ... d) The key of reference for indexed files is
      *> unchanged."  GR10 is an ALL FORMATS rule; the two legs below
      *> are the only two organizations Format 2 admits.
      *>
      *> LEG I — THE KEY OF REFERENCE (GR10 d).  One indexed file, prime
      *> key P1/P2/P3 carrying AAAAA/BBBBB/CCCCC and an ALTERNATE key
      *> whose order is the exact REVERSE (Z3/Z2/Z1), so the two walks
      *> diverge and the answer names which one ran.
      *>   I-ST : START B KEY IS NOT LESS THAN the alternate key makes
      *>          the ALTERNATE the key of reference (§2023:14.9.41.4 GR16).
      *>   I-N1 : the first READ NEXT then delivers the LOWEST alternate
      *>          key, Z1 — the record whose prime key is P3, CCCCC
      *>          (§2023:14.9.30.4 GR21 indexed rule d) 1.).
      *>   I-A  : the other connector locks the record whose PRIME key
      *>          is P3 with a random READ ... WITH LOCK (§2023:12.4.5.9.4
      *>          GR5 — manual locking obtains a lock only with the
      *>          explicit phrase).
      *>   I-R  : B now executes a FORMAT-2 random READ on its PRIME
      *>          key P3.  §2023:14.9.30.4 GR30/GR31 would establish the
      *>          prime key as B's key of reference "for this retrieval"
      *>          — but the record is locked by another file connector,
      *>          so GR9 + §2023:9.1.13.8 GR1 make it '51' and 14.9.30.4 GR10 d)
      *>          leaves the key of reference UNCHANGED: still the
      *>          alternate.  GR10 a) likewise leaves the file position
      *>          indicator at Z1.
      *>   I-N2 : THE DISCRIMINATOR.  A READ NEXT under ACCESS DYNAMIC
      *>          continues in the key of reference (GR30/GR31 —
      *>          "this key of reference is also used for retrievals by
      *>          any subsequent executions of sequential format READ
      *>          statements"), so it delivers the next record in
      *>          ALTERNATE order after Z1: Z2, whose data is BBBBB.
      *>          Had the refused READ established the prime key of
      *>          reference and moved the indicator to P3, this READ
      *>          would answer '10' — P3 is the LAST record in prime
      *>          order (kb/Work PB338).
      *>
      *> LEG R — THE FILE POSITION INDICATOR (GR10 a).  One relative
      *> file, five records.  §2023:14.9.30.4 GR29: "For a relative file,
      *> execution of a READ statement sets the file position indicator
      *> to the value contained in the data item referenced by the
      *> RELATIVE KEY clause for the file".
      *>   R-N1 : a sequential READ NEXT leaves the indicator at RRN 1.
      *>   R-A  : the other connector locks RRN 4.
      *>   R-R  : B's FORMAT-2 random READ of RRN 4 is refused '51', and
      *>          GR10 a) forbids GR29's assignment — the indicator is
      *>          still 1.
      *>   R-N2 : so the next sequential READ delivers RRN 2 (GR21
      *>          relative rule c), "greater than the file position
      *>          indicator"), NOT RRN 5.
      *>
      *> EXPECTED, derived before it was observed:
      *>   I-ST=00 I-N1=00 CCCCC I-A=00 I-R=51 I-N2=00 BBBBB
      *>   R-N1=00 RK=0001 R-A=00 R-R=51 R-N2=00 RK=0002
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB338RND.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEED-I ASSIGN TO "pb338rnd-i.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS I-KEY
               ALTERNATE RECORD KEY IS I-ALT
               FILE STATUS IS ST0.
           SELECT IA ASSIGN TO "pb338rnd-i.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS IA-KEY
               ALTERNATE RECORD KEY IS IA-ALT
               FILE STATUS IS STIA
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT IB ASSIGN TO "pb338rnd-i.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IB-KEY
               ALTERNATE RECORD KEY IS IB-ALT
               FILE STATUS IS STIB
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT SEED-R ASSIGN TO "pb338rnd-r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST0.
           SELECT RA ASSIGN TO "pb338rnd-r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS KRA
               FILE STATUS IS STRA
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT RB ASSIGN TO "pb338rnd-r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS KRB
               FILE STATUS IS STRB
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
       DATA DIVISION.
       FILE SECTION.
       FD SEED-I.
       01 IS-REC.
          05 I-KEY  PIC X(2).
          05 I-ALT  PIC X(2).
          05 I-DATA PIC X(5).
       FD IA.
       01 IA-REC.
          05 IA-KEY  PIC X(2).
          05 IA-ALT  PIC X(2).
          05 IA-DATA PIC X(5).
       FD IB.
       01 IB-REC.
          05 IB-KEY  PIC X(2).
          05 IB-ALT  PIC X(2).
          05 IB-DATA PIC X(5).
       FD SEED-R.
       01 RS-REC PIC X(5).
       FD RA.
       01 RA-REC PIC X(5).
       FD RB.
       01 RB-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 ST0  PIC XX.
       01 STIA PIC XX.
       01 STIB PIC XX.
       01 STRA PIC XX.
       01 STRB PIC XX.
       01 KRA  PIC 9(4).
       01 KRB  PIC 9(4).
       01 N    PIC 9(4).
       01 SEQ  PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           PERFORM SEED-INDEXED.
           PERFORM LEG-INDEXED.
           PERFORM SEED-RELATIVE.
           PERFORM LEG-RELATIVE.
           STOP RUN.

       SEED-INDEXED.
           OPEN OUTPUT SEED-I.
           MOVE "P1" TO I-KEY.
           MOVE "Z3" TO I-ALT.
           MOVE "AAAAA" TO I-DATA.
           WRITE IS-REC.
           MOVE "P2" TO I-KEY.
           MOVE "Z2" TO I-ALT.
           MOVE "BBBBB" TO I-DATA.
           WRITE IS-REC.
           MOVE "P3" TO I-KEY.
           MOVE "Z1" TO I-ALT.
           MOVE "CCCCC" TO I-DATA.
           WRITE IS-REC.
           CLOSE SEED-I.

       LEG-INDEXED.
           OPEN I-O IA.
           OPEN I-O IB.
           MOVE "Z1" TO IB-ALT.
           START IB KEY IS NOT LESS THAN IB-ALT.
           DISPLAY "I-ST=" STIB.
           READ IB NEXT RECORD.
           DISPLAY "I-N1=" STIB " " IB-DATA.
           MOVE "P3" TO IA-KEY.
           READ IA WITH LOCK.
           DISPLAY "I-A =" STIA.
           MOVE "P3" TO IB-KEY.
           READ IB KEY IS IB-KEY.
           DISPLAY "I-R =" STIB.
           READ IB NEXT RECORD.
           DISPLAY "I-N2=" STIB " " IB-DATA.
           CLOSE IA.
           CLOSE IB.

       SEED-RELATIVE.
           OPEN OUTPUT SEED-R.
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > 5
               MOVE N TO SEQ
               MOVE SEQ TO RS-REC
               WRITE RS-REC
           END-PERFORM.
           CLOSE SEED-R.

       LEG-RELATIVE.
           OPEN I-O RA.
           OPEN I-O RB.
           READ RB NEXT RECORD.
           DISPLAY "R-N1=" STRB " RK=" KRB.
           MOVE 4 TO KRA.
           READ RA WITH LOCK.
           DISPLAY "R-A =" STRA.
           MOVE 4 TO KRB.
           READ RB.
           DISPLAY "R-R =" STRB.
           READ RB NEXT RECORD.
           DISPLAY "R-N2=" STRB " RK=" KRB.
           CLOSE RA.
           CLOSE RB.
*>--- test
*> id: file-record-pointer-refused-85
*> rules: [GR-14.9.30.4-13, GR-13.18.60.4-23]
*> portable: unverified
*>---
      *> kb/Work PB4838 - file-record-pointer-keyed-round-trip is introduced by COBOL-2002: a file record holding a data-pointer
      *> is a strongly-typed group (13.18.60.3 SR14), and the TYPEDEF clause (13.18.58) does not exist in X3.23-1985, so the
      *> record is refused below 2002 on the type declaration's own introduction gate.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FILERECPTRREFUSED.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TF ASSIGN TO "filerecptrrefused.dat"
              ORGANIZATION SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD TF.
       01 FREC TYPE T-REC.
       WORKING-STORAGE SECTION.
       01 T-REC IS TYPEDEF STRONG.
          05 TKEY PIC 9(2).
          05 TPTR USAGE POINTER.
       PROCEDURE DIVISION.
           OPEN OUTPUT TF
           MOVE 1 TO TKEY OF FREC
           WRITE FREC
           CLOSE TF
           STOP RUN.
*>--- test
*> id: file-record-pointer-keyed-round-trip
*> rules: [GR-14.9.30.4-13, GR-13.18.60.4-23, DOC-A.1-216]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB4838 - an INDEXED and a RELATIVE file whose record is a strongly-typed group (13.18.60.3 SR14) holding a
      *> data-pointer: the pointer rides the file as its 8-position token (DOC-A.1-216) and a READ, a READ KEY and a REWRITE
      *> restore it. 14.9.30.4 GR13 c): "If no exception condition exists, the record is made available in the record area" - the
      *> record as the file holds it, so the pointer read equals the pointer written (8.8.4.2.16) and the based item reached
      *> through it is the item addressed when the record was written, also after a REWRITE replaced the pointer and a READ
      *> by KEY found the record again. The pointer leaf follows the key in the record, so the key window is unaffected.
      *> (cite.py --check OK for 14.9.30.4 13).) The introducing edition is COBOL-2002 (the TYPEDEF clause, 13.18.58).
      *> Expected: the indexed record 05 comes back with AAAA, the REWRITE makes the next READ KEY give BBBB; the relative
      *> record comes back with its key 07 and BBBB; a READ KEY for an absent key leaves status 23 and the record area as it was.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FILERECPTRKEYED.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX ASSIGN TO "filerecptrkeyed.ix"
              ORGANIZATION INDEXED ACCESS DYNAMIC
              RECORD KEY IS KK OF IREC FILE STATUS FS.
           SELECT RL ASSIGN TO "filerecptrkeyed.rl"
              ORGANIZATION RELATIVE ACCESS SEQUENTIAL
              FILE STATUS FS.
       DATA DIVISION.
       FILE SECTION.
       FD IX.
       01 IREC TYPE T-IX.
       FD RL.
       01 RREC TYPE T-REC.
       WORKING-STORAGE SECTION.
       01 T-REC IS TYPEDEF STRONG.
          05 TA PIC 9(2).
          05 TP USAGE POINTER.
       01 T-IX IS TYPEDEF STRONG.
          05 KK PIC XX.
          05 IP USAGE POINTER.
          05 IQ USAGE POINTER OCCURS 2.
       01 FS PIC XX.
       01 X PIC X(4) VALUE "AAAA".
       01 Y PIC X(4) VALUE "BBBB".
       01 BX PIC X(4) BASED.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT IX
           MOVE "05" TO KK OF IREC
           SET IP OF IREC TO ADDRESS OF X
           SET IQ OF IREC(2) TO ADDRESS OF Y
           WRITE IREC
           DISPLAY "WRITE " FS
           CLOSE IX
           OPEN I-O IX
           MOVE "05" TO KK OF IREC
           READ IX KEY KK OF IREC
           DISPLAY "READ " FS
           SET ADDRESS OF BX TO IP OF IREC
           DISPLAY BX
           IF IQ OF IREC(1) = NULL
              DISPLAY "IQ1 NULL"
           END-IF
           SET ADDRESS OF BX TO IQ OF IREC(2)
           DISPLAY BX
           SET IP OF IREC TO ADDRESS OF Y
           REWRITE IREC
           DISPLAY "REWRITE " FS
           MOVE "05" TO KK OF IREC
           READ IX KEY KK OF IREC
           SET ADDRESS OF BX TO IP OF IREC
           DISPLAY BX
           MOVE "99" TO KK OF IREC
           READ IX KEY KK OF IREC
           DISPLAY "ABSENT " FS
           SET ADDRESS OF BX TO IP OF IREC
           DISPLAY KK OF IREC " " BX
           CLOSE IX
           OPEN OUTPUT RL
           SET TP OF RREC TO ADDRESS OF Y
           MOVE 7 TO TA OF RREC
           WRITE RREC
           DISPLAY "WRITE " FS
           CLOSE RL
           OPEN INPUT RL
           INITIALIZE RREC
           READ RL
           DISPLAY "READ " FS
           SET ADDRESS OF BX TO TP OF RREC
           DISPLAY TA OF RREC " " BX
           CLOSE RL
           GOBACK.
END PROGRAM FILERECPTRKEYED.
*>--- test
*> id: file-record-message-tag-refused-2014
*> rules: [GR-14.9.30.4-13, GR-13.18.60.4-9]
*> portable: unverified
*>---
      *> kb/Work PB4838 - the message-tag half of file-record-pointer-and-message-tag-round-trip is introduced by COBOL-2023
      *> (USAGE MESSAGE-TAG, 13.18.60.4 GR9; Annex E.2 item 25), so a file record that holds one is refused below it, on the
      *> tag's own introduction gate; the strongly-typed group and the file statements are all older.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FILERECTAGREFUSED.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TF ASSIGN TO "filerectagrefused.dat"
              ORGANIZATION SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD TF.
       01 FREC TYPE T-REC.
       WORKING-STORAGE SECTION.
       01 T-REC IS TYPEDEF STRONG.
          05 TKEY PIC 9(2).
          05 TTAG USAGE MESSAGE-TAG.
       PROCEDURE DIVISION.
           OPEN OUTPUT TF
           MOVE 1 TO TKEY OF FREC
           WRITE FREC
           CLOSE TF
           STOP RUN.
*>--- test
*> id: file-record-pointer-and-message-tag-round-trip
*> rules: [GR-14.9.30.4-13, GR-13.18.60.4-9, GR-13.18.60.4-23, GR-13.18.60.4-24, GR-13.18.5.4-4, DOC-A.1-212, DOC-A.1-216]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB4838 - a FILE record (FD) whose record is a strongly-typed group holding a data-pointer, a program-pointer and
      *> a message-tag leaf (13.18.60.3 SR14 admits all of them only in a strongly-typed group).
      *> 14.9.30.4 GR13 c): "If no exception condition exists, the record is made available in the record area" - the record
      *> the file holds, so what a WRITE put into the file is what a later READ makes available, whatever the representation of
      *> its leaves. 13.18.60.4 GR23/GR24/GR26/GR9 leave the representation of a pointer and a message tag to the implementor;
      *> the owner decided (2026-11-06) that the file carries the leaf's 8-position token and that READ restores the reference
      *> it names within the run unit (docs/CONFORMANCE.md section 7, DOC-A.1-212 and DOC-A.1-216). So the pointer read equals the
      *> pointer written (8.8.4.2.16: equal when they reference the same address), the based item reached through it is the item
      *> addressed when the record was written, the program-pointer read equals the one written, and a message tag that was NULL
      *> (13.18.63.4 GR4) is NULL again.
      *> A token this run unit never produced (here: eight bytes of a plain record) is not NULL, and a reference through such a
      *> data-pointer is not a reference to a valid address of storage: 13.18.5.4 GR4 sets EC-BOUND-PTR. The message tag read from
      *> such eight bytes is likewise not NULL.
      *> The statement paths: WRITE to a file that is not open leaves I-O status 48 (14.9.51.4 / 9.1.13.1) and the file unchanged;
      *> a READ after the last record leaves status 10 and the record area as it was.
      *> (cite.py --check OK for 14.9.30.4 13), 13.18.5.4 4) and 13.18.60.4 9).)
      *> Expected: the records 07 and 09 come back with their pointers, REWRITE of record 07 with the other pointer is read back,
      *> the foreign token is not NULL, and the dereference is handled as EC-BOUND-PTR.
       >>TURN EC-BOUND-PTR CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FILERECPTR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TF ASSIGN TO "filerecptr.dat"
              ORGANIZATION SEQUENTIAL FILE STATUS FS.
           SELECT RAWF ASSIGN TO "filerecptr.raw"
              ORGANIZATION SEQUENTIAL FILE STATUS FS.
           SELECT XF ASSIGN TO "filerecptr.raw"
              ORGANIZATION SEQUENTIAL FILE STATUS FS.
       DATA DIVISION.
       FILE SECTION.
       FD TF.
       01 FREC TYPE T-REC.
       FD RAWF.
       01 RAW-REC.
          05 RAW-KEY PIC X(2).
          05 RAW-PTR PIC X(8).
          05 RAW-PRG PIC X(8).
          05 RAW-TAG PIC X(8).
       FD XF.
       01 XREC TYPE T-REC.
       WORKING-STORAGE SECTION.
       01 T-REC IS TYPEDEF STRONG.
          05 TKEY PIC 9(2).
          05 TPTR USAGE POINTER.
          05 TPRG USAGE PROGRAM-POINTER.
          05 TTAG USAGE MESSAGE-TAG.
       01 WS-REC TYPE T-REC.
       01 WS-A PIC X(4) VALUE "AAAA".
       01 WS-B PIC X(4) VALUE "BBBB".
       01 BX PIC X(4) BASED.
       01 PP USAGE PROGRAM-POINTER.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-BP SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-PTR.
       D-BP-P.
           DISPLAY "HANDLED " FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           SET PP TO ENTRY "TARGETPROG"
           OPEN OUTPUT TF
           MOVE 7 TO TKEY OF WS-REC
           SET TPTR OF WS-REC TO ADDRESS OF WS-A
           SET TPRG OF WS-REC TO PP
           SET TTAG OF WS-REC TO NULL
           MOVE WS-REC TO FREC
           WRITE FREC
           DISPLAY "WRITE " FS
           MOVE 9 TO TKEY OF WS-REC
           SET TPTR OF WS-REC TO ADDRESS OF WS-B
           MOVE WS-REC TO FREC
           WRITE FREC
           DISPLAY "WRITE " FS
           CLOSE TF
           WRITE FREC
           DISPLAY "WRITE CLOSED " FS
           OPEN INPUT TF
           PERFORM 3 TIMES
              READ TF
              DISPLAY "READ " FS
              IF FS = "00"
                 SET ADDRESS OF BX TO TPTR OF FREC
                 DISPLAY TKEY OF FREC " " BX
                 IF TPRG OF FREC = PP
                    DISPLAY "PROGRAM-POINTER SAME"
                 ELSE
                    DISPLAY "PROGRAM-POINTER DIFFERENT"
                 END-IF
                 IF TPRG OF FREC = NULL
                    DISPLAY "PROGRAM-POINTER NULL"
                 END-IF
                 IF TTAG OF FREC = NULL
                    DISPLAY "TAG NULL"
                 END-IF
              ELSE
                 SET ADDRESS OF BX TO TPTR OF FREC
                 DISPLAY TKEY OF FREC " " BX " unchanged"
              END-IF
           END-PERFORM
           CLOSE TF
           OPEN I-O TF
           READ TF
           SET TPTR OF FREC TO ADDRESS OF WS-B
           REWRITE FREC
           DISPLAY "REWRITE " FS
           CLOSE TF
           OPEN INPUT TF
           READ TF
           SET ADDRESS OF BX TO TPTR OF FREC
           DISPLAY TKEY OF FREC " " BX
           CLOSE TF
           OPEN OUTPUT RAWF
           MOVE "11" TO RAW-KEY
           MOVE X"7F00000000000001" TO RAW-PTR
           MOVE X"7F00000000000002" TO RAW-PRG
           MOVE X"0000000000000009" TO RAW-TAG
           WRITE RAW-REC
           CLOSE RAWF
           OPEN INPUT XF
           READ XF
           DISPLAY "FOREIGN READ " FS
           IF TPTR OF XREC = NULL
              DISPLAY "FOREIGN POINTER NULL"
           ELSE
              DISPLAY "FOREIGN POINTER NOT NULL"
           END-IF
           IF TTAG OF XREC = NULL
              DISPLAY "FOREIGN TAG NULL"
           ELSE
              DISPLAY "FOREIGN TAG NOT NULL"
           END-IF
           SET ADDRESS OF BX TO TPTR OF XREC
           DISPLAY BX
           DISPLAY "DONE"
           CLOSE XF
           STOP RUN.
       END PROGRAM FILERECPTR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TARGETPROG.
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM TARGETPROG.
