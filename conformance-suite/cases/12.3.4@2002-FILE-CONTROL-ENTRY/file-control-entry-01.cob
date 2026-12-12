      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5978-file-name-as-data-cites-2002
      *> rules: [2002-FMT-12.3.4.1]
      *> portable: unverified
      *>---
      *> kb/Work PB5978. A refusal at 2002. §2002:8.4.1: "In order to
      *> use a resource, a statement shall contain a reference that
      *> uniquely identifies that resource." FX is a file-name, which
      *> the file control entry declares (§2002:12.3.4: "The file
      *> control entry declares the relevant physical attributes of a
      *> file"), so MOVE FX TO Y names no data item and is refused
      *> (COBOL1639). The message cites the 2002 clauses, where it
      *> cited §2023:12.4.5 and §2023:8.4.2.1 before the fix.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5978F2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FX ASSIGN TO "pb5978f2.dat".
       DATA DIVISION.
       FILE SECTION.
       FD FX.
       01 FX-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 Y PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FX TO Y
           DISPLAY "NOT REFUSED"
           STOP RUN.
      *>--- test
      *> id: g2fc01_four_formats_every_clause
      *> rules: [2002-FMT-12.3.4.1, 2002-FMT-12.3.4.10.1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:12.3.4.1 - the four general formats of the file control
      *> entry (indexed, relative, sequential, sort-merge), ending "where
      *> collating-sequence-clause is described in 12.3.4.6"
      *>   cite.py --check -> OK. Every clause of every 2002 format is
      *> written once: Format 1 IX: OPTIONAL, ASSIGN TO literal, ACCESS
      *> DYNAMIC, ALTERNATE RECORD KEY data-name WITH DUPLICATES and
      *> record-key-name SOURCE IS, file-level and key-level COLLATING
      *> SEQUENCE, FILE STATUS, LOCK MODE AUTOMATIC WITH LOCK ON MULTIPLE
      *> RECORDS, ORGANIZATION INDEXED, RECORD KEY, RESERVE 2 AREAS,
      *> SHARING WITH READ ONLY. Format 2 RL: ACCESS RANDOM, LOCK MODE
      *> MANUAL ... RECORD, ORGANIZATION RELATIVE, RELATIVE KEY, RESERVE 1
      *> AREA, SHARING WITH NO OTHER. Format 3 SQ: ACCESS SEQUENTIAL, LOCK
      *> ON RECORD, ORGANIZATION IS SEQUENTIAL, PADDING CHARACTER IS
      *> literal-2, RESERVE 3, SHARING WITH ALL OTHER; SQ2: ASSIGN TO literal-1 USING data-name-1 and
      *> PADDING CHARACTER IS data-name-8; SQ3: ASSIGN USING data-name-1
      *> and the bare SEQUENTIAL (ORGANIZATION IS omitted). Format 4 SF:
      *> ASSIGN TO literal, ORGANIZATION IS SEQUENTIAL.
      *> Not written: Format 3's optional RECORD DELIMITER clause, left
      *> to its own row (2002-FMT-12.3.4.11.1). It "may be specified
      *> only for variable-length records" (§2002:12.3.4.11.2 SR1 ->
      *> cite.py OK), and every file here is fixed-length (implicit
      *> RECORD clause, §2002:13.16.41.3 GR6 -> cite.py OK).
      *> §2002:12.3.4.10.1 - PADDING CHARACTER IS {data-name-1 | literal-1};
      *> both forms (SQ literal "*", SQ2 data-name PAD-CH). The clause is
      *> "an obsolete element" (§2002:12.3.4.10 -> cite.py OK): warning
      *> COBOL0903 does not fail the case. §2002:12.3.4.10.2 SR1/SR3 hold
      *> (one-character literal; PAD-CH PIC X in working-storage) ->
      *> cite.py OK.
      *> Each leg fails if its entry is refused at 2002 or its connector
      *> does not behave as its organization requires.
      *> DERIVATION OF THE EXPECTED OUTPUT:
      *>  IX: the third WRITE duplicates alternate key ALT2, allowed WITH
      *>   DUPLICATES -> "02" (§2002:9.1.12.1: "the record just written
      *>   created a duplicate key value for at least one alternate record
      *>   key for which duplicates are allowed" -> cite.py OK). READ NEXT
      *>   follows the prime key ascending under NATIVE: K001, K002, K003.
      *>   KEY IS IX-ALT "ALT1" -> K001. IX-SPL is "the concatenation of
      *>   all occurrences of data-name-2 in the order specified"
      *>   (§2002:12.3.4.5.3 GR2 -> cite.py OK): "CC"&"DD" -> K003.
      *>  RL: writes 00; random READ 5 -> 00 FIVE; READ 3 has no record ->
      *>   23 (§2002:9.1.12.4: "an attempt is made to randomly access a
      *>   record that does not exist in the physical file" -> cite.py OK).
      *>  SQ: ALPHA, BETA in write order, then 10 (§2002:9.1.12.3: "the end
      *>   of the physical file has been reached" -> cite.py OK).
      *>  SQ2: 00 GAMMA; SQ3: DELTA; SF ascending: APPLE, FIG, PEAR.
      *>  Every record field is PIC X(8) (IX-REC 12), space-filled.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2FC01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A1 IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL IX ASSIGN TO "G2FC1IX.DAT"
               ACCESS MODE IS DYNAMIC
               ALTERNATE RECORD KEY IS IX-ALT WITH DUPLICATES
               ALTERNATE RECORD KEY IS IX-SPL SOURCE IS IX-A IX-B
               COLLATING SEQUENCE IS A1
               COLLATING SEQUENCE OF IX-ALT IS A1
               FILE STATUS IS FS-IX
               LOCK MODE IS AUTOMATIC WITH LOCK ON MULTIPLE RECORDS
               ORGANIZATION IS INDEXED
               RECORD KEY IS IX-KEY
               RESERVE 2 AREAS
               SHARING WITH READ ONLY.
           SELECT RL ASSIGN TO "G2FC1RL.DAT"
               ACCESS MODE IS RANDOM
               FILE STATUS IS FS-RL
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORD
               ORGANIZATION IS RELATIVE
               RELATIVE KEY IS RL-K
               RESERVE 1 AREA
               SHARING WITH NO OTHER.
           SELECT SQ ASSIGN TO "G2FC1SQ.DAT"
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS FS-SQ
               LOCK MODE IS MANUAL WITH LOCK ON RECORD
               ORGANIZATION IS SEQUENTIAL
               PADDING CHARACTER IS "*"
               RESERVE 3
               SHARING WITH ALL OTHER.
           SELECT SQ2 ASSIGN TO "G2FC1XX.DAT" USING SQ2-NAME
               PADDING CHARACTER IS PAD-CH
               FILE STATUS IS FS-SQ2.
           SELECT SQ3 ASSIGN USING SQ3-NAME
               SEQUENTIAL.
           SELECT SF ASSIGN TO "G2FC1SF.TMP"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  IX.
       01  IX-REC.
           05 IX-KEY   PIC X(4).
           05 IX-ALT   PIC X(4).
           05 IX-A     PIC X(2).
           05 IX-B     PIC X(2).
       FD  RL.
       01  RL-REC      PIC X(8).
       FD  SQ.
       01  SQ-REC      PIC X(8).
       FD  SQ2.
       01  SQ2-REC     PIC X(8).
       FD  SQ3.
       01  SQ3-REC     PIC X(8).
       SD  SF.
       01  SF-REC      PIC X(8).
       WORKING-STORAGE SECTION.
       01  FS-IX       PIC XX.
       01  FS-RL       PIC XX.
       01  FS-SQ       PIC XX.
       01  FS-SQ2      PIC XX.
       01  RL-K        PIC 9(4).
       01  SQ2-NAME    PIC X(20) VALUE "G2FC1S2.DAT".
       01  SQ3-NAME    PIC X(20) VALUE "G2FC1S3.DAT".
       01  PAD-CH      PIC X VALUE "#".
       01  EOF         PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
      *> Format 1 (indexed)
           OPEN OUTPUT IX.
           MOVE "K003ALT2CCDD" TO IX-REC. WRITE IX-REC.
           MOVE "K001ALT1AABB" TO IX-REC. WRITE IX-REC.
           MOVE "K002ALT2EEFF" TO IX-REC. WRITE IX-REC.
           DISPLAY "IX WRITE " FS-IX.
           CLOSE IX.
           OPEN INPUT IX.
           MOVE "N" TO EOF.
           PERFORM UNTIL EOF = "Y"
               READ IX NEXT RECORD
                   AT END MOVE "Y" TO EOF
                   NOT AT END DISPLAY "IX " IX-REC
               END-READ
           END-PERFORM.
           MOVE "ALT1" TO IX-ALT.
           READ IX KEY IS IX-ALT
               INVALID KEY DISPLAY "IX ALT INVALID"
               NOT INVALID KEY DISPLAY "IX ALT " IX-KEY
           END-READ.
           MOVE "CC" TO IX-A. MOVE "DD" TO IX-B.
           READ IX KEY IS IX-SPL
               INVALID KEY DISPLAY "IX SPL INVALID"
               NOT INVALID KEY DISPLAY "IX SPL " IX-KEY
           END-READ.
           CLOSE IX.
      *> Format 2 (relative)
           OPEN OUTPUT RL.
           MOVE 2 TO RL-K. MOVE "TWO" TO RL-REC. WRITE RL-REC.
           MOVE 5 TO RL-K. MOVE "FIVE" TO RL-REC. WRITE RL-REC.
           DISPLAY "RL WRITE " FS-RL.
           CLOSE RL.
           OPEN INPUT RL.
           MOVE 5 TO RL-K.
           READ RL INVALID KEY DISPLAY "RL 5 INVALID".
           DISPLAY "RL 5 " FS-RL " " RL-REC.
           MOVE 3 TO RL-K.
           READ RL INVALID KEY DISPLAY "RL 3 INVALID " FS-RL.
           CLOSE RL.
      *> Format 3 (sequential)
           OPEN OUTPUT SQ.
           MOVE "ALPHA" TO SQ-REC. WRITE SQ-REC.
           MOVE "BETA" TO SQ-REC. WRITE SQ-REC.
           CLOSE SQ.
           OPEN INPUT SQ.
           MOVE "N" TO EOF.
           PERFORM UNTIL EOF = "Y"
               READ SQ
                   AT END MOVE "Y" TO EOF DISPLAY "SQ END " FS-SQ
                   NOT AT END DISPLAY "SQ " SQ-REC
               END-READ
           END-PERFORM.
           CLOSE SQ.
           OPEN OUTPUT SQ2.
           MOVE "GAMMA" TO SQ2-REC. WRITE SQ2-REC.
           CLOSE SQ2.
           OPEN INPUT SQ2.
           READ SQ2 AT END DISPLAY "SQ2 EMPTY".
           DISPLAY "SQ2 " FS-SQ2 " " SQ2-REC.
           CLOSE SQ2.
           OPEN OUTPUT SQ3.
           MOVE "DELTA" TO SQ3-REC. WRITE SQ3-REC.
           CLOSE SQ3.
           OPEN INPUT SQ3.
           READ SQ3 AT END DISPLAY "SQ3 EMPTY".
           DISPLAY "SQ3 " SQ3-REC.
           CLOSE SQ3.
      *> Format 4 (sort-merge)
           SORT SF ON ASCENDING KEY SF-REC
               INPUT PROCEDURE IS REL-P
               OUTPUT PROCEDURE IS RET-P.
           GOBACK.
       REL-P.
           MOVE "PEAR" TO SF-REC. RELEASE SF-REC.
           MOVE "APPLE" TO SF-REC. RELEASE SF-REC.
           MOVE "FIG" TO SF-REC. RELEASE SF-REC.
       RET-P.
           MOVE "N" TO EOF.
           PERFORM UNTIL EOF = "Y"
               RETURN SF
                   AT END MOVE "Y" TO EOF
                   NOT AT END DISPLAY "SF " SF-REC
               END-RETURN
           END-PERFORM.
       END PROGRAM G2FC01.
      *>--- test
      *> id: g2ext01_external_entries_own_status
      *> rules: [2002-GR-12.3.4.3-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:12.3.4.3 GR1 - for an external file connector "all file
      *> control entries in the run unit that reference this file
      *> connector shall have" items a) to m); h) "The same
      *> specification of the PADDING CHARACTER clause. If data-name-8
      *> is specified, it shall reference an external data item."
      *>   cite.py --check "§2002:12.3.4.3 GR1" -> OK (both quotes)
      *> The 2002 list has NO FILE STATUS item: each entry may name its
      *> own, non-external status item. §2002:13.16.20.3 GR2a: the FD
      *> with EXTERNAL gives "an external file connector" (cite.py OK),
      *> so both programs' entries reference ONE connector.
      *> G2EXT08 and G2EXT10 write identical entries for XF (OPTIONAL,
      *> sequential, RESERVE 2, PADDING CHARACTER IS the external EXT-PAD)
      *> except FILE STATUS: FS-A in G2EXT08, FS-B in G2EXT10, both
      *> local working-storage items.
      *> DERIVATION OF THE EXPECTED OUTPUT:
      *>   G2EXT08 OPEN OUTPUT, WRITE AAAA      => P1 OPEN 00 / P1 WRITE 00
      *>   G2EXT10 WRITEs BBBB on the SAME open connector, then CLOSEs it
      *>                                        => P2 WRITE 00 / P2 CLOSE 00
      *>   G2EXT08 reopens INPUT and reads both records in order, then
      *>   at end                               => P1 OPEN 00 / P1 READ 00
      *>   AAAA / P1 READ 00 BBBB / P1 END 10
      *> A leg fails if the differing FILE STATUS items are refused (the
      *> 2023 item i) applied at 2002), if the PADDING CHARACTER entries
      *> are refused, or if the two entries do not share one connector
      *> (P2 WRITE not 00, or the file lacks BBBB).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EXT08.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL XF ASSIGN TO "G2EXT08.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               RESERVE 2 AREAS
               PADDING CHARACTER IS EXT-PAD
               FILE STATUS IS FS-A.
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL.
       01  XR          PIC X(4).
       WORKING-STORAGE SECTION.
       01  EXT-PAD IS EXTERNAL PIC X.
       01  FS-A        PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT XF.
           DISPLAY "P1 OPEN " FS-A.
           MOVE "AAAA" TO XR. WRITE XR.
           DISPLAY "P1 WRITE " FS-A.
           CALL "G2EXT10".
           OPEN INPUT XF.
           DISPLAY "P1 OPEN " FS-A.
           READ XF AT END CONTINUE END-READ.
           DISPLAY "P1 READ " FS-A " " XR.
           READ XF AT END CONTINUE END-READ.
           DISPLAY "P1 READ " FS-A " " XR.
           READ XF AT END CONTINUE END-READ.
           DISPLAY "P1 END " FS-A.
           CLOSE XF.
           GOBACK.
       END PROGRAM G2EXT08.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EXT10.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL XF ASSIGN TO "G2EXT08.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               RESERVE 2 AREAS
               PADDING CHARACTER IS EXT-PAD
               FILE STATUS IS FS-B.
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL.
       01  XR          PIC X(4).
       WORKING-STORAGE SECTION.
       01  EXT-PAD IS EXTERNAL PIC X.
       01  FS-B        PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "BBBB" TO XR. WRITE XR.
           DISPLAY "P2 WRITE " FS-B.
           CLOSE XF.
           DISPLAY "P2 CLOSE " FS-B.
           GOBACK.
       END PROGRAM G2EXT10.
      *>--- test
      *> id: g2opt01_optional_open_modes
      *> rules: [2002-GR-12.3.4.3-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:12.3.4.3 GR2 - "The OPTIONAL phrase applies only to files
      *> opened in the input, I-O, or extend mode. Its specification is
      *> required for physical files that are not necessarily present
      *> each time the runtime element is executed."
      *>   cite.py --check "§2002:12.3.4.3 GR2" (both sentences) -> OK
      *> §2002:9.1.12.1 GR4: "I-O status = 05. An OPEN statement is
      *> successfully executed but the file is described as optional
      *> and the physical file is not present at the time the OPEN
      *> statement is executed. If the open mode is I-O or extend, the
      *> physical file has been created."  -> cite.py OK §2002:9.1.12.1
      *> §2002:9.1.12.3 GR1c: status 10 when "a sequential READ
      *> statement is attempted for the first time on a file described
      *> as optional and the physical file is not present"
      *>   -> cite.py OK §2002:9.1.12.3
      *> §2002:9.1.12.5 GR4: status 35 when "an OPEN statement with
      *> the INPUT, I-O, or EXTEND phrase is attempted on a file that is
      *> not described as optional and the physical file is not
      *> present"  -> cite.py OK §2002:9.1.12.5
      *> §2002:14.8.26.2 SR2: EXTEND only with sequential access, so the
      *> relative and indexed entries say ACCESS MODE IS SEQUENTIAL.
      *> Each case runs in a fresh directory: no file exists at start.
      *> XO is an OPTIONAL entry, XN the same entry without OPTIONAL,
      *> for X = SQ (sequential), RL (relative), IX (indexed). The
      *> physical file is named by ASSIGN USING, so one entry reaches a
      *> fresh absent file in each open mode.
      *> DERIVATION OF THE EXPECTED OUTPUT (per organization X):
      *>   INPUT, optional, absent: OPEN 05, first READ 10 (AT END)
      *>                                         => X OPT INPUT 05 10
      *>   INPUT, not optional, absent: 35       => X NON INPUT 35
      *>   I-O, optional, absent: 05 and the physical file has been
      *>     created, so a non-optional OPEN INPUT of that same file
      *>     then succeeds, 00                   => X OPT I-O 05 00
      *>   I-O, not optional, absent: 35         => X NON I-O 35
      *>   EXTEND, optional, absent: 05, created => X OPT EXTEND 05 00
      *>   EXTEND, not optional, absent: 35      => X NON EXTEND 35
      *>   OUTPUT, optional, absent: GR2 - OPTIONAL does not apply to
      *>     output mode, so an ordinary OPEN OUTPUT: 00
      *>                                         => X OPT OUTPUT 00
      *> A leg fails if OPTIONAL is ignored (35 for an OPT line), if an
      *> absent non-optional file is opened (00/05 for a NON line), if
      *> I-O/EXTEND does not create the file (35 after 05), or if
      *> OPTIONAL is wrongly applied to OUTPUT (05).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OPT01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL SQO ASSIGN USING NSQO
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
           SELECT SQN ASSIGN USING NSQN
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
           SELECT OPTIONAL RLO ASSIGN USING NRLO
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT RLN ASSIGN USING NRLN
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT OPTIONAL IXO ASSIGN USING NIXO
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IXO-K FILE STATUS IS FS.
           SELECT IXN ASSIGN USING NIXN
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IXN-K FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  SQO.
       01  SQO-R       PIC X(4).
       FD  SQN.
       01  SQN-R       PIC X(4).
       FD  RLO.
       01  RLO-R       PIC X(4).
       FD  RLN.
       01  RLN-R       PIC X(4).
       FD  IXO.
       01  IXO-R.
           05  IXO-K   PIC X(4).
       FD  IXN.
       01  IXN-R.
           05  IXN-K   PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS          PIC XX.
       01  FS1         PIC XX.
       01  NSQO        PIC X(20).
       01  NSQN        PIC X(20).
       01  NRLO        PIC X(20).
       01  NRLN        PIC X(20).
       01  NIXO        PIC X(20).
       01  NIXN        PIC X(20).
       01  SUF         PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
      *> INPUT mode
           MOVE "I" TO SUF. PERFORM SET-NAMES.
           OPEN INPUT SQO. MOVE FS TO FS1.
           READ SQO AT END CONTINUE END-READ.
           DISPLAY "SQ OPT INPUT " FS1 " " FS.
           CLOSE SQO.
           OPEN INPUT SQN. DISPLAY "SQ NON INPUT " FS.
           OPEN INPUT RLO. MOVE FS TO FS1.
           READ RLO AT END CONTINUE END-READ.
           DISPLAY "RL OPT INPUT " FS1 " " FS.
           CLOSE RLO.
           OPEN INPUT RLN. DISPLAY "RL NON INPUT " FS.
           OPEN INPUT IXO. MOVE FS TO FS1.
           READ IXO AT END CONTINUE END-READ.
           DISPLAY "IX OPT INPUT " FS1 " " FS.
           CLOSE IXO.
           OPEN INPUT IXN. DISPLAY "IX NON INPUT " FS.
      *> I-O mode: the OPT file is created, then opened INPUT through
      *> the non-optional entry
           MOVE "U" TO SUF. PERFORM SET-NAMES.
           OPEN I-O SQO. MOVE FS TO FS1. CLOSE SQO.
           OPEN I-O SQN. DISPLAY "SQ NON I-O " FS.
           MOVE NSQO TO NSQN.
           OPEN INPUT SQN. DISPLAY "SQ OPT I-O " FS1 " " FS.
           CLOSE SQN.
           OPEN I-O RLO. MOVE FS TO FS1. CLOSE RLO.
           OPEN I-O RLN. DISPLAY "RL NON I-O " FS.
           MOVE NRLO TO NRLN.
           OPEN INPUT RLN. DISPLAY "RL OPT I-O " FS1 " " FS.
           CLOSE RLN.
           OPEN I-O IXO. MOVE FS TO FS1. CLOSE IXO.
           OPEN I-O IXN. DISPLAY "IX NON I-O " FS.
           MOVE NIXO TO NIXN.
           OPEN INPUT IXN. DISPLAY "IX OPT I-O " FS1 " " FS.
           CLOSE IXN.
      *> EXTEND mode, likewise
           MOVE "E" TO SUF. PERFORM SET-NAMES.
           OPEN EXTEND SQO. MOVE FS TO FS1. CLOSE SQO.
           OPEN EXTEND SQN. DISPLAY "SQ NON EXTEND " FS.
           MOVE NSQO TO NSQN.
           OPEN INPUT SQN. DISPLAY "SQ OPT EXTEND " FS1 " " FS.
           CLOSE SQN.
           OPEN EXTEND RLO. MOVE FS TO FS1. CLOSE RLO.
           OPEN EXTEND RLN. DISPLAY "RL NON EXTEND " FS.
           MOVE NRLO TO NRLN.
           OPEN INPUT RLN. DISPLAY "RL OPT EXTEND " FS1 " " FS.
           CLOSE RLN.
           OPEN EXTEND IXO. MOVE FS TO FS1. CLOSE IXO.
           OPEN EXTEND IXN. DISPLAY "IX NON EXTEND " FS.
           MOVE NIXO TO NIXN.
           OPEN INPUT IXN. DISPLAY "IX OPT EXTEND " FS1 " " FS.
           CLOSE IXN.
      *> OUTPUT mode: OPTIONAL does not apply
           MOVE "O" TO SUF. PERFORM SET-NAMES.
           OPEN OUTPUT SQO. DISPLAY "SQ OPT OUTPUT " FS. CLOSE SQO.
           OPEN OUTPUT RLO. DISPLAY "RL OPT OUTPUT " FS. CLOSE RLO.
           OPEN OUTPUT IXO. DISPLAY "IX OPT OUTPUT " FS. CLOSE IXO.
           GOBACK.
       SET-NAMES.
           MOVE SPACES TO NSQO NSQN NRLO NRLN NIXO NIXN.
           STRING "G2OSQO" SUF ".DAT" DELIMITED BY SIZE INTO NSQO.
           STRING "G2OSQN" SUF ".DAT" DELIMITED BY SIZE INTO NSQN.
           STRING "G2ORLO" SUF ".DAT" DELIMITED BY SIZE INTO NRLO.
           STRING "G2ORLN" SUF ".DAT" DELIMITED BY SIZE INTO NRLN.
           STRING "G2OIXO" SUF ".DAT" DELIMITED BY SIZE INTO NIXO.
           STRING "G2OIXN" SUF ".DAT" DELIMITED BY SIZE INTO NIXN.
       END PROGRAM G2OPT01.
      *>--- test
      *> id: g2asg01_assign_using_content
      *> rules: [2002-GR-12.3.4.3-4]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:12.3.4.3 GR4 - "When the USING phrase is specified, the
      *> meaning and rules for the allowable content of the data item
      *> referenced by data-name-1 are defined by the implementor. The
      *> consistency rules, if any, that apply between the content of
      *> the data item referenced by data-name-1 and either the
      *> specification of device-name-1 or the value of literal-1 are
      *> defined by the implementor."
      *>   cite.py --check "§2002:12.3.4.3 GR4" (both sentences) -> OK
      *> §2002:12.3.4.3 GR3b: with USING the connector "is associated
      *> with a physical file identified by the content of the data item
      *> referenced by data-name-1"  -> cite.py OK §2002:12.3.4.3 GR3b
      *> §2002:9.1.12.5 GR2: status 31 when "the content of the data
      *> item referenced by the data-name specified in the USING phrase
      *> of the file control entry is not consistent with the
      *> specification"  -> cite.py OK §2002:9.1.12.5
      *> THE IMPLEMENTOR'S DEFINITIONS (docs/conformance/7/DOC-A.1-73 and
      *> DOC-A.1-10): the content with leading and trailing spaces
      *> removed IS the assign target, mapped to a host path by exactly
      *> the rule that maps literal-1; content empty after that removal
      *> names no file (OPEN unsuccessful, '31'); and there are NO
      *> consistency rules between the content and literal-1 - where
      *> both are written the content alone identifies the file.
      *> DERIVATION OF THE EXPECTED OUTPUT:
      *>   A: content "  G2ASGA.DAT" (leading and trailing spaces): OPEN
      *>     OUTPUT 00, WRITE AAAA; the literal entry CHKA "G2ASGA.DAT"
      *>     reaches the same file: OPEN INPUT 00, READ AAAA
      *>                         => OPENA=00 / READA=00 AAAA
      *>   B: content "G2ASGB" (no extension) is mapped as the literal
      *>     "G2ASGB" is, so CHKB reads it back
      *>                         => OPENB=00 / READB=00 BBBB
      *>   M: ASSIGN TO "G2ASGM.DAT" USING WS-NAME, content
      *>     "G2ASGE.DAT": no consistency rule, so the OPEN succeeds and
      *>     the content wins - G2ASGM.DAT is never created (optional
      *>     CHKM opens 05) and CHKE reads EEEE from G2ASGE.DAT
      *>                         => OPENM=00 / CHKM=05 / READE=00 EEEE
      *>   blank content: no file named, the OPEN is unsuccessful
      *>                         => BLANK=31
      *> A leg fails if the spaces are kept (CHKA 05), if the content
      *> and the literal map differently (CHKB 05), if a consistency
      *> rule is imposed or the literal is used (OPENM not 00, CHKM 00),
      *> or if a blank content opens a file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ASG01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DYN ASSIGN USING WS-NAME
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST-D.
           SELECT MIX ASSIGN TO "G2ASGM.DAT" USING WS-NAME
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST-M.
           SELECT OPTIONAL CHKA ASSIGN TO "G2ASGA.DAT"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST-C.
           SELECT OPTIONAL CHKB ASSIGN TO "G2ASGB"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST-C.
           SELECT OPTIONAL CHKM ASSIGN TO "G2ASGM.DAT"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST-C.
           SELECT OPTIONAL CHKE ASSIGN TO "G2ASGE.DAT"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST-C.
       DATA DIVISION.
       FILE SECTION.
       FD  DYN.
       01  DYN-REC     PIC X(4).
       FD  MIX.
       01  MIX-REC     PIC X(4).
       FD  CHKA.
       01  CHKA-REC    PIC X(4).
       FD  CHKB.
       01  CHKB-REC    PIC X(4).
       FD  CHKM.
       01  CHKM-REC    PIC X(4).
       FD  CHKE.
       01  CHKE-REC    PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-NAME     PIC X(20).
       01  ST-D        PIC XX.
       01  ST-M        PIC XX.
       01  ST-C        PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "  G2ASGA.DAT" TO WS-NAME.
           OPEN OUTPUT DYN.
           DISPLAY "OPENA=" ST-D.
           MOVE "AAAA" TO DYN-REC. WRITE DYN-REC.
           CLOSE DYN.
           OPEN INPUT CHKA.
           MOVE SPACES TO CHKA-REC.
           READ CHKA AT END CONTINUE END-READ.
           DISPLAY "READA=" ST-C " " CHKA-REC.
           CLOSE CHKA.
           MOVE "G2ASGB" TO WS-NAME.
           OPEN OUTPUT DYN.
           DISPLAY "OPENB=" ST-D.
           MOVE "BBBB" TO DYN-REC. WRITE DYN-REC.
           CLOSE DYN.
           OPEN INPUT CHKB.
           MOVE SPACES TO CHKB-REC.
           READ CHKB AT END CONTINUE END-READ.
           DISPLAY "READB=" ST-C " " CHKB-REC.
           CLOSE CHKB.
           MOVE "G2ASGE.DAT" TO WS-NAME.
           OPEN OUTPUT MIX.
           DISPLAY "OPENM=" ST-M.
           MOVE "EEEE" TO MIX-REC. WRITE MIX-REC.
           CLOSE MIX.
           OPEN INPUT CHKM.
           DISPLAY "CHKM=" ST-C.
           CLOSE CHKM.
           OPEN INPUT CHKE.
           MOVE SPACES TO CHKE-REC.
           READ CHKE AT END CONTINUE END-READ.
           DISPLAY "READE=" ST-C " " CHKE-REC.
           CLOSE CHKE.
           MOVE SPACES TO WS-NAME.
           OPEN OUTPUT DYN.
           DISPLAY "BLANK=" ST-D.
           GOBACK.
       END PROGRAM G2ASG01.
      *>--- test
      *> id: g2seq01_sequential_format_padding
      *> rules: [2002-GR-12.3.4.3-8]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:12.3.4.3 GR8 - "The sequential format defines a file
      *> connector for a sequential file."
      *>   cite.py --check "§2002:12.3.4.3 GR8" "The sequential format
      *>   defines a file connector for a sequential file" -> OK
      *> The 2002 sequential format (Format 3) carries the PADDING
      *> CHARACTER clause, with data-name-8 or literal-2; 2023's Format 3
      *> has none. This case writes Format 3 entries WITH that clause:
      *> F1 with literal-2 and ORGANIZATION IS SEQUENTIAL, F2 with
      *> data-name-8 and the ORGANIZATION clause omitted (§2002:12.3.4.9.2
      *> GR5: "When the ORGANIZATION clause is not specified, sequential
      *> organization is implied" -> cite.py OK).
      *> §2002:12.3.4.10: "The PADDING CHARACTER clause is an obsolete
      *> element in this International Standard" -> cite.py OK; so the
      *> compiler may warn (COBOL0903), which does not fail the case.
      *> §2002:12.3.4.10.2 SR3: data-name-1 "shall be a one-character
      *> data item of category alphanumeric, defined in the
      *> working-storage, local-storage, or linkage section" -> cite.py
      *> OK; PADC is PIC X in working-storage.
      *> §2002:12.3.4.10.3 GR1: on input "a logical record that consists
      *> solely of padding characters shall be ignored" -> cite.py OK;
      *> no record written here consists solely of '*' or '#', so no
      *> record may be dropped.
      *> DERIVATION OF THE EXPECTED OUTPUT: each connector is a
      *> sequential file connector, so (§2002:12.3.4.9.2 GR2) a record is
      *> identified by "a predecessor-successor relationship established
      *> when the record is placed into the file" and (§2002:12.3.4.4.3
      *> GR2a) sequential READs return the records in WRITE order,
      *> including a record added by OPEN EXTEND; past the last record
      *> the READ takes AT END with status 10 (§2002:9.1.12.3).
      *>   F1: OUTPUT HELLO, WORLD; EXTEND AGAIN
      *>       => F1:00 / F1:HELLO / F1:WORLD / F1:AGAIN / F1:END 10
      *>   F2: OUTPUT ONE, TWO; EXTEND THREE
      *>       => F2:00 / F2:ONE / F2:TWO / F2:THREE / F2:END 10
      *> A leg fails if the entry is refused at 2002, if the connector
      *> is not sequential (no EXTEND, or another order), or if a record
      *> is lost to padding.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SEQ01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "G2SEQ1.DAT"
               ORGANIZATION IS SEQUENTIAL
               PADDING CHARACTER IS "*"
               FILE STATUS IS ST1.
           SELECT F2 ASSIGN TO "G2SEQ2.DAT"
               ACCESS MODE IS SEQUENTIAL
               PADDING CHARACTER IS PADC
               FILE STATUS IS ST2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1          PIC X(10).
       FD  F2.
       01  R2          PIC X(10).
       WORKING-STORAGE SECTION.
       01  PADC        PIC X VALUE "#".
       01  ST1         PIC XX.
       01  ST2         PIC XX.
       01  WS-EOF      PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1.
           DISPLAY "F1:" ST1.
           MOVE "HELLO" TO R1. WRITE R1.
           MOVE "WORLD" TO R1. WRITE R1.
           CLOSE F1.
           OPEN EXTEND F1.
           MOVE "AGAIN" TO R1. WRITE R1.
           CLOSE F1.
           OPEN INPUT F1.
           MOVE "N" TO WS-EOF.
           PERFORM UNTIL WS-EOF = "Y"
               READ F1
                   AT END MOVE "Y" TO WS-EOF
                          DISPLAY "F1:END " ST1
                   NOT AT END DISPLAY "F1:" R1
               END-READ
           END-PERFORM.
           CLOSE F1.
           OPEN OUTPUT F2.
           DISPLAY "F2:" ST2.
           MOVE "ONE" TO R2. WRITE R2.
           MOVE "TWO" TO R2. WRITE R2.
           CLOSE F2.
           OPEN EXTEND F2.
           MOVE "THREE" TO R2. WRITE R2.
           CLOSE F2.
           OPEN INPUT F2.
           MOVE "N" TO WS-EOF.
           PERFORM UNTIL WS-EOF = "Y"
               READ F2
                   AT END MOVE "Y" TO WS-EOF
                          DISPLAY "F2:END " ST2
                   NOT AT END DISPLAY "F2:" R2
               END-READ
           END-PERFORM.
           CLOSE F2.
           GOBACK.
       END PROGRAM G2SEQ01.
      *>--- test
      *> id: g2fce01_clauses_any_order_with_padding
      *> rules: [2002-SR-12.3.4.2-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:12.3.4.2 SR1 - SELECT first, the clauses after it in any
      *> order, including the 2002 Format 3 PADDING CHARACTER clause.
      *>   cite.py --check "§2002:12.3.4.2 SR1" "The clauses that follow
      *>   the SELECT clause may appear in any order" -> OK
      *> The 2002 Format 3 (sequential) prints PADDING CHARACTER among the
      *> clauses that follow SELECT, so SR1 frees its position too:
      *>   F1 - PADDING CHARACTER IS "*" straight after SELECT, then
      *>        RESERVE, ORGANIZATION, FILE STATUS, ASSIGN last;
      *>   F2 - FILE STATUS, ACCESS MODE, ASSIGN, then PADDING CHARACTER
      *>        IS PADC last (data-name form);
      *>   FX - Format 1: RECORD KEY, FILE STATUS, ACCESS MODE,
      *>        ORGANIZATION, ASSIGN last;
      *>   FR - Format 2: RELATIVE KEY, ORGANIZATION, ACCESS MODE, FILE
      *>        STATUS, ASSIGN last.
      *> The order in which a clause is written carries no meaning, so
      *> each file must behave as if its clauses were in format order.
      *> The SELECT-first half is the refusal g2fce02-select-not-first.
      *> §2002:12.3.4.10: "The PADDING CHARACTER clause is an obsolete
      *> element in this International Standard" (cite.py OK): the
      *> compiler may warn (COBOL0903); that does not fail the case.
      *> DERIVATION OF THE EXPECTED OUTPUT:
      *>   F1, F2 - sequential: §2002:12.3.4.4.3 GR2a, records are read in
      *>     the order WRITE established (cite.py OK); no record consists
      *>     solely of padding characters, so none is ignored
      *>     (§2002:12.3.4.10.3 GR1, cite.py OK); after the last record
      *>     the READ takes AT END => F1=ABCD / F1=EFGH / F1=END and
      *>     F2=WXYZ / F2=END; every OPEN reports 00 (the FS-O lines).
      *>   FX - indexed, random: READ with RECORD KEY K2 returns the
      *>     record written with key K2 => FX=K2TWO.
      *>   FR - relative, random: READ with RELATIVE KEY 3 returns the
      *>     record written at relative record number 3 => FR=THREE.
      *> A leg fails if any ordering is refused at 2002, or if a clause
      *> written out of format order is lost (wrong status data item,
      *> wrong key, wrong organization).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2FCE01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 PADDING CHARACTER IS "*"
               RESERVE 2 AREAS
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST1
               ASSIGN TO "G2FCE1.DAT".
           SELECT F2 FILE STATUS IS ST2
               ACCESS MODE IS SEQUENTIAL
               ASSIGN TO "G2FCE2.DAT"
               PADDING CHARACTER IS PADC.
           SELECT FX RECORD KEY IS FX-KEY
               FILE STATUS IS STX
               ACCESS MODE IS RANDOM
               ORGANIZATION IS INDEXED
               ASSIGN TO "G2FCEX.DAT".
           SELECT FR RELATIVE KEY IS RK
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               FILE STATUS IS STR
               ASSIGN TO "G2FCER.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1          PIC X(4).
       FD  F2.
       01  R2          PIC X(4).
       FD  FX.
       01  RX.
           05  FX-KEY  PIC XX.
           05  FX-DAT  PIC X(3).
       FD  FR.
       01  RR          PIC X(5).
       WORKING-STORAGE SECTION.
       01  PADC        PIC X VALUE "#".
       01  ST1         PIC XX.
       01  ST2         PIC XX.
       01  STX         PIC XX.
       01  STR         PIC XX.
       01  RK          PIC 9.
       01  WS-EOF      PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1.
           DISPLAY "FS-O1=" ST1.
           MOVE "ABCD" TO R1. WRITE R1.
           MOVE "EFGH" TO R1. WRITE R1.
           CLOSE F1.
           OPEN INPUT F1.
           MOVE "N" TO WS-EOF.
           PERFORM UNTIL WS-EOF = "Y"
               READ F1
                   AT END MOVE "Y" TO WS-EOF
                          DISPLAY "F1=END"
                   NOT AT END DISPLAY "F1=" R1
               END-READ
           END-PERFORM.
           CLOSE F1.
           OPEN OUTPUT F2.
           DISPLAY "FS-O2=" ST2.
           MOVE "WXYZ" TO R2. WRITE R2.
           CLOSE F2.
           OPEN INPUT F2.
           MOVE "N" TO WS-EOF.
           PERFORM UNTIL WS-EOF = "Y"
               READ F2
                   AT END MOVE "Y" TO WS-EOF
                          DISPLAY "F2=END"
                   NOT AT END DISPLAY "F2=" R2
               END-READ
           END-PERFORM.
           CLOSE F2.
           OPEN OUTPUT FX.
           DISPLAY "FS-OX=" STX.
           MOVE "K1ONE" TO RX. WRITE RX INVALID KEY CONTINUE END-WRITE.
           MOVE "K2TWO" TO RX. WRITE RX INVALID KEY CONTINUE END-WRITE.
           CLOSE FX.
           OPEN INPUT FX.
           MOVE "K2" TO FX-KEY.
           MOVE SPACES TO FX-DAT.
           READ FX INVALID KEY DISPLAY "FX=MISS" END-READ.
           DISPLAY "FX=" RX.
           CLOSE FX.
           OPEN OUTPUT FR.
           DISPLAY "FS-OR=" STR.
           MOVE 1 TO RK. MOVE "ONE" TO RR.
           WRITE RR INVALID KEY CONTINUE END-WRITE.
           MOVE 3 TO RK. MOVE "THREE" TO RR.
           WRITE RR INVALID KEY CONTINUE END-WRITE.
           CLOSE FR.
           OPEN INPUT FR.
           MOVE 3 TO RK.
           MOVE SPACES TO RR.
           READ FR INVALID KEY DISPLAY "FR=MISS" END-READ.
           DISPLAY "FR=" RR.
           CLOSE FR.
           GOBACK.
       END PROGRAM G2FCE01.
      *>--- test
      *> id: g2fce02-select-not-first
      *> rules: [2002-SR-12.3.4.2-1]
      *> portable: unverified
      *>---
      *> §2002:12.3.4.2 SR1 - a file control entry that does not open
      *> with its SELECT clause is refused.
      *>   cite.py --check "§2002:12.3.4.2 SR1" "The SELECT clause shall be
      *>   specified first in the file control entry" -> OK
      *> The entry for F1 writes its PADDING CHARACTER clause (a 2002
      *> Format 3 clause) before SELECT; the same entry with SELECT first
      *> is accepted (g2fce01_clauses_any_order_with_padding), so the
      *> only defect is the clause order. Expected: the syntax
      *> diagnostic at the misplaced clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2FCE02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           PADDING CHARACTER IS "*" SELECT F1
               ASSIGN TO "G2FCE2N.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1          PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1.
           CLOSE F1.
           STOP RUN.
      *>--- test
      *> id: pb5871-assign-using-alphabetic-2002
      *> rules: [2002-SR-12.3.4.2-7]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB5871 - §2002:12.3.4.2 SR7: "Data-name-1 shall
      *>   reference an alphanumeric data item and shall not be
      *>   subordinate to the file description entry for file-name-1."
      *>   §2002:8.5.2.1: "An alphabetic data item may be specified
      *>   wherever an elementary alphanumeric data item is permitted as
      *>   an operand. Where an alphabetic data item is not expressly
      *>   permitted, the alphabetic data item is treated as though it
      *>   were an alphanumeric data item." WS-ALPHA is PIC A, so at
      *>   COBOL-2002 it names the file in ASSIGN USING as a PIC X item
      *>   does. The record written is read back, so the file was
      *>   named by the PIC A item's value: FOUR. COBOL-2014
      *>   withdrew the sentence (§2014:E.2), so the same source is
      *>   refused at 2014 and 2023 (pb5871-assign-using-alphabetic-
      *>   refused).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5871A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F4 ASSIGN USING WS-ALPHA.
       DATA DIVISION.
       FILE SECTION.
       FD  F4.
       01  R4          PIC X(8).
       WORKING-STORAGE SECTION.
       01  WS-ALPHA    PIC A(11) VALUE "PB5871ASGNA".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F4.
           MOVE "FOUR" TO R4.
           WRITE R4.
           CLOSE F4.
           MOVE SPACES TO R4.
           OPEN INPUT F4.
           READ F4 AT END DISPLAY "F4 EMPTY".
           DISPLAY "F4 ALPHABETIC " R4.
           CLOSE F4.
           GOBACK.
       END PROGRAM PB5871A.
      *>--- test
      *> id: g2aql01_assign_using_qualified
      *> rules: [2002-SR-12.3.4.2-8]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:12.3.4.2 SR8 - "Data-name-1 may be qualified."
      *>   cite.py --check "§2002:12.3.4.2 SR8" -> OK
      *> §2002:12.3.4.3 GR3b: with USING the connector "is associated
      *> with a physical file identified by the content of the data item
      *> referenced by data-name-1"  -> cite.py OK §2002:12.3.4.3 GR3
      *> Two items share the name FNAME (FNAME OF G1, FNAME OF G2), so
      *> only a qualified data-name-1 can name either. F1 is assigned
      *> USING FNAME OF G1 (content G2AQLA.DAT), F2 USING FNAME IN G2
      *> (content G2AQLB.DAT). The implementor's content rule
      *> (docs/conformance DOC-A.1-73: the trimmed content is the
      *> assign target, mapped as literal-1 is) lets the literal
      *> entries CHKA/CHKB reach the same files.
      *> DERIVATION OF THE EXPECTED OUTPUT:
      *>   F1 written with AAAA goes to the file G1's FNAME names; F2's
      *>   only file is G2AQLB.DAT, so after F1 alone G2AQLB.DAT is
      *>   absent (OPTIONAL CHKB opens 05)  => F1=00 / CHKB1=05
      *>   CHKA reads it back                => CHKA=00 AAAA
      *>   F2 written with BBBB, read by CHKB => F2=00 / CHKB2=00 BBBB
      *>   CHKA still holds AAAA (F2 did not reach G1's file)
      *>                                     => CHKA2=00 AAAA
      *> A leg fails if the qualified form is refused, if a qualifier is
      *> ignored so both SELECTs reach one FNAME (CHKB1 00 or CHKA2
      *> BBBB), or if the content is not that of the qualified item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2AQL01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN USING FNAME OF G1
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST-1.
           SELECT F2 ASSIGN USING FNAME IN G2
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST-2.
           SELECT OPTIONAL CHKA ASSIGN TO "G2AQLA.DAT"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST-C.
           SELECT OPTIONAL CHKB ASSIGN TO "G2AQLB.DAT"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST-C.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC      PIC X(4).
       FD  F2.
       01  F2-REC      PIC X(4).
       FD  CHKA.
       01  CHKA-REC    PIC X(4).
       FD  CHKB.
       01  CHKB-REC    PIC X(4).
       WORKING-STORAGE SECTION.
       01  G1.
           05 FNAME    PIC X(20) VALUE "G2AQLA.DAT".
       01  G2.
           05 FNAME    PIC X(20) VALUE "G2AQLB.DAT".
       01  ST-1        PIC XX.
       01  ST-2        PIC XX.
       01  ST-C        PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1.
           DISPLAY "F1=" ST-1.
           MOVE "AAAA" TO F1-REC. WRITE F1-REC.
           CLOSE F1.
           OPEN INPUT CHKB.
           DISPLAY "CHKB1=" ST-C.
           CLOSE CHKB.
           OPEN INPUT CHKA.
           MOVE SPACES TO CHKA-REC.
           READ CHKA AT END CONTINUE END-READ.
           DISPLAY "CHKA=" ST-C " " CHKA-REC.
           CLOSE CHKA.
           OPEN OUTPUT F2.
           DISPLAY "F2=" ST-2.
           MOVE "BBBB" TO F2-REC. WRITE F2-REC.
           CLOSE F2.
           OPEN INPUT CHKB.
           MOVE SPACES TO CHKB-REC.
           READ CHKB AT END CONTINUE END-READ.
           DISPLAY "CHKB2=" ST-C " " CHKB-REC.
           CLOSE CHKB.
           OPEN INPUT CHKA.
           MOVE SPACES TO CHKA-REC.
           READ CHKA AT END CONTINUE END-READ.
           DISPLAY "CHKA2=" ST-C " " CHKA-REC.
           CLOSE CHKA.
           GOBACK.
       END PROGRAM G2AQL01.
