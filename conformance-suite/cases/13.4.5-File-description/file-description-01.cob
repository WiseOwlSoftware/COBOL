      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1c11_linage_counter_external_global
      *> rules: [GR-13.4.5.4-3]
      *> accept: [85, 2002]
      *>---
      *> ISO §2023:13.4.5.4 GR3 — LINAGE-COUNTER of an EXTERNAL file is
      *>   external; of a GLOBAL file, a global name
      *> Rule: "If the file description entry for a sequential file
      *>   contains the LINAGE clause and the EXTERNAL clause, the
      *>   LINAGE-COUNTER data item is an external data item. If the
      *>   file description entry for a sequential file contains the
      *>   LINAGE clause and the GLOBAL clause, LINAGE-COUNTER is a
      *>   global name."
      *>   cite.py --check 13.4.5.4 "the LINAGE-COUNTER data item is
      *>   an external data item" -> OK  §2023:13.4.5.4 GR3  (General rules)
      *>   cite.py --check 13.4.5.4 "LINAGE-COUNTER is a global name"
      *>   -> OK  §2023:13.4.5.4 GR3  (General rules)
      *>   cite.py --check 13.18.34.4 "The value of LINAGE-COUNTER is
      *>   automatically set to one at the time an OPEN statement with
      *>   the OUTPUT phrase is executed for the associated file"
      *>   -> OK  §2023:13.18.34.4 GR7d  (printed under "7) a)")
      *>   cite.py --check 13.18.34.4 "When the ADVANCING phrase of the
      *>   WRITE statement is not specified, the LINAGE-COUNTER is
      *>   incremented by the value one"
      *>   -> OK  §2023:13.18.34.4 GR7c.3  (printed under "7) a)")
      *> GF is GLOBAL in L1C11C; the contained program L1C11CG names
      *> LINAGE-COUNTER with and without the qualifier OF GF (GF's is
      *> the only LINAGE-COUNTER visible there). XF is EXTERNAL and
      *> described identically in L1C11C and in the separately
      *> compiled program L1C11CX, which names its LINAGE-COUNTER.
      *> Page sizes (20, 10) are never exceeded, so every WRITE adds 1.
      *> Derivation:
      *>   MAIN GF=   3 XF=   2  after OPEN OUTPUT (both 1), two
      *>                         WRITEs to GF and one to XF.
      *>   CG GF=   3            the global name in the containee is
      *>                         the containing program's counter.
      *>   CG GF=   4            after the containee's WRITE to GF
      *>                         (unqualified reference).
      *>   MAIN GF=   4          the containing program sees it.
      *>   CX XF=   2            the external item is the one counter
      *>                         of the run unit: L1C11C's value.
      *>   CX XF=   3            after L1C11CX's own WRITE to XF.
      *>   MAIN XF=   3          L1C11C sees L1C11CX's increment.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C11C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT GF ASSIGN TO "L1C11CG.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT XF ASSIGN TO "L1C11CX.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD GF IS GLOBAL
           LINAGE IS 20 LINES.
       01 GF-REC PIC X(4).
       FD XF IS EXTERNAL
           LINAGE IS 10 LINES.
       01 XF-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 W-G PIC 9(4).
       01 W-X PIC 9(4).
       01  W-G-E PIC ZZZ9.
       01  W-X-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT GF XF.
           MOVE "G001" TO GF-REC.
           WRITE GF-REC.
           MOVE "G002" TO GF-REC.
           WRITE GF-REC.
           MOVE "X001" TO XF-REC.
           WRITE XF-REC.
           MOVE LINAGE-COUNTER OF GF TO W-G.
           MOVE LINAGE-COUNTER OF XF TO W-X.
           MOVE W-G TO W-G-E
           MOVE W-X TO W-X-E
           DISPLAY "MAIN GF=" W-G-E " XF=" W-X-E.
           CALL "L1C11CG".
           MOVE LINAGE-COUNTER OF GF TO W-G.
           MOVE W-G TO W-G-E
           DISPLAY "MAIN GF=" W-G-E.
           CALL "L1C11CX".
           MOVE LINAGE-COUNTER OF XF TO W-X.
           MOVE W-X TO W-X-E
           DISPLAY "MAIN XF=" W-X-E.
           CLOSE GF XF.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C11CG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C-G PIC 9(4).
       01  C-G-E PIC ZZZ9.
       PROCEDURE DIVISION.
       CG-P.
           MOVE LINAGE-COUNTER OF GF TO C-G.
           MOVE C-G TO C-G-E
           DISPLAY "CG GF=" C-G-E.
           MOVE "G003" TO GF-REC.
           WRITE GF-REC.
           MOVE LINAGE-COUNTER TO C-G.
           MOVE C-G TO C-G-E
           DISPLAY "CG GF=" C-G-E.
           EXIT PROGRAM.
       END PROGRAM L1C11CG.
       END PROGRAM L1C11C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C11CX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "L1C11CX.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD XF IS EXTERNAL
           LINAGE IS 10 LINES.
       01 XF-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 C-X PIC 9(4).
       01  C-X-E PIC ZZZ9.
       PROCEDURE DIVISION.
       CX-P.
           MOVE LINAGE-COUNTER TO C-X.
           MOVE C-X TO C-X-E
           DISPLAY "CX XF=" C-X-E.
           MOVE "X002" TO XF-REC.
           WRITE XF-REC.
           MOVE LINAGE-COUNTER OF XF TO C-X.
           MOVE C-X TO C-X-E
           DISPLAY "CX XF=" C-X-E.
           EXIT PROGRAM.
       END PROGRAM L1C11CX.
      *>--- test
      *> id: w73b-pb1237-fd-sd-without-select
      *> rules: [SR-13.4.5.3-1, SR-13.4.6.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB1237 / PB1290 - ISO 13.4.5.3 SR1 (FD) and 13.4.6.3 SR1
      *> (SD): "File-name-1 shall be specified in a file control entry."
      *> F9 and S9 have no SELECT. Before the fix both compiled clean and
      *> the FD's records resolved against a file with no assignment.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W73BFDSR1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "w73b_fd1.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(10).
       FD F9.
       01 R9 PIC X(10).
       SD S9.
       01 RS9 PIC X(10).
       PROCEDURE DIVISION.
           MOVE "X" TO R9.
           DISPLAY R9.
           STOP RUN.
      *>--- test
      *> id: pb345_record_less_fd_area_85
      *> rules: [SR-13.4.5.3-3, GR-14.9.30.4-6]
      *> portable: unverified
      *>---
      *> The COBOL-85 twin of 2023/pb345_record_less_fd_area (kb/Work
      *> PB345), now its edition-gate witness (kb/Work PB5071). The
      *> permission of §2023:13.4.5.3 SR3 to write a file description
      *> entry with NO record description entries is COBOL-2002's:
      *> 1985 states the requirement with no exception in each I-O
      *> module, §1985:VII.3.2.3 SR3 (sequential) and §1985:VIII.3.2.3
      *> SR3 (relative): "One or more record description entries must
      *> follow the file description entry." So the two record-less
      *> FDs below (FIN, RLF), legal from 2002, are refused at 85.
      *> This twin had claimed the opposite ("carry no edition gate")
      *> and pinned the acceptance; the 1985 text overturns it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB345R85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FOUT ASSIGN TO "pb345r85.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS-OUT.
           SELECT FIN ASSIGN TO "pb345r85.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS-IN.
           SELECT RLF ASSIGN TO "pb345l85.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK
               FILE STATUS IS FS-RL.
       DATA DIVISION.
       FILE SECTION.
       FD  FOUT.
       01  OREC PIC X(20).
       FD  FIN RECORD CONTAINS 20 CHARACTERS.
       FD  RLF RECORD CONTAINS 5 CHARACTERS.
       WORKING-STORAGE SECTION.
       01  FS-OUT PIC XX.
       01  FS-IN  PIC XX.
       01  FS-RL  PIC XX.
       01  RK     PIC 9(4).
       01  BUF    PIC X(20).
       01  NUMBUF PIC 9(5).
       01  RBUF   PIC X(5).
       PROCEDURE DIVISION.
       PB4305-LEAD.
           OPEN OUTPUT FOUT
           MOVE "ABCDEFGHIJKLMNOPQRST" TO OREC
           WRITE OREC
           MOVE "12345ABCDEFGHIJKLMNO" TO OREC
           WRITE OREC
           CLOSE FOUT
           OPEN INPUT FIN
           DISPLAY "OPEN=" FS-IN
           READ FIN INTO BUF
               AT END DISPLAY "UNEXPECTED-AT-END-1"
           END-READ
           DISPLAY "R1=" FS-IN " [" BUF "]"
           MOVE 99999 TO NUMBUF
           READ FIN INTO NUMBUF
               AT END DISPLAY "UNEXPECTED-AT-END-2"
           END-READ
           DISPLAY "R2=" FS-IN " [" NUMBUF "]"
           READ FIN INTO BUF
               AT END DISPLAY "R3=" FS-IN
           END-READ
           CLOSE FIN
           MOVE 1 TO RK
           MOVE "ZZ" TO FS-RL
           READ RLF INTO RBUF
               INVALID KEY CONTINUE
           END-READ
           DISPLAY "RD1=" FS-RL
           OPEN OUTPUT RLF
           DISPLAY "OO=" FS-RL
           CLOSE RLF
           DISPLAY "CL=" FS-RL
           OPEN I-O RLF
           MOVE 1 TO RK
           MOVE "ZZ" TO FS-RL
           READ RLF INTO RBUF
               INVALID KEY CONTINUE
           END-READ
           DISPLAY "RD2=" FS-RL
           CLOSE RLF
           STOP RUN.
      *>--- test
      *> id: pb1238_fd_formats_admitted
      *> rules: [SR-13.4.5.3-5, SR-13.4.5.3-7, FMT-13.4.5.2, 1985-SR-X.4.2.3-1, 1985-SR-X.4.2.3-2, 1985-SR-XIII.2.3.3-2, 1985-SR-XIII.3.2.3-1, 1985-SR-XIII.3.2.3-3]
      *> accept: [85]
      *>---
      *> EVERY CLAUSE A FILE DESCRIPTION FORMAT PRINTS IS ADMITTED IN IT (kb/Work PB1238).
      *> ISO/IEC 1989:2023 §2023:13.4.5.3 SR5: "Format 1 is the file description entry for a
      *> sequential file"; SR7: "Format 2 is the file description entry for a relative file
      *> or an indexed file". The rendered §2023:13.4.5.2 Format 1 carries IS GLOBAL, BLOCK
      *> CONTAINS, the RECORD clause, the LINAGE clause and CODE-SET; Format 2 carries IS
      *> GLOBAL, BLOCK CONTAINS and the RECORD clause. The per-format admissibility screen
      *> (COBOL2604) must refuse NONE of them — this program fails to compile if the
      *> screen's table drops a clause from the format that prints it. LABEL RECORDS is the
      *> COBOL-85 clause that stood in every '85 FD format. The relative leg then proves the
      *> Format 2 clauses bound: record 3 written at RELATIVE KEY 3 reads back at key 3
      *> (§2023:14.9.30.4), so the display is REL-REC-03.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1238FA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL1 IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ ASSIGN TO "pb1238sq.txt".
           SELECT RL ASSIGN TO "pb1238rl.dat" ORGANIZATION RELATIVE
               ACCESS MODE RANDOM RELATIVE KEY RK.
       DATA DIVISION.
       FILE SECTION.
       FD SQ IS GLOBAL LABEL RECORDS STANDARD BLOCK CONTAINS 2 RECORDS
             RECORD CONTAINS 10 CHARACTERS LINAGE IS 20 LINES
             CODE-SET IS AL1.
       01 SQ-REC PIC X(10).
       FD RL IS GLOBAL LABEL RECORDS STANDARD BLOCK CONTAINS 2 RECORDS
             RECORD CONTAINS 10 CHARACTERS.
       01 RL-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       PROCEDURE DIVISION.
       PB4305-LEAD.
           OPEN OUTPUT RL
           MOVE 3 TO RK
           MOVE "REL-REC-03" TO RL-REC
           WRITE RL-REC INVALID KEY CONTINUE END-WRITE
           CLOSE RL
           OPEN INPUT RL
           MOVE SPACES TO RL-REC
           MOVE 3 TO RK
           READ RL INVALID KEY CONTINUE END-READ
           DISPLAY RL-REC
           CLOSE RL
           EXIT PROGRAM.
       END PROGRAM PB1238FA.
      *>--- test
      *> id: pb1171_report_file_legal_references
      *> rules: [SR-13.4.5.3-8, SR-13.4.5.3-9, SR-13.18.46.3-3]
      *> accept: [85, 2002]
      *>---
      *> kb/Work PB1171 - the procedure-division references a REPORT
      *> file admits: the USE statement, OPEN OUTPUT and CLOSE (and the
      *> report writer's own INITIATE / GENERATE / TERMINATE, which name
      *> the report, not the file).
      *> RULE (13.4.5.3 SR9): "The subject of a file description entry
      *> that specifies a REPORT clause may be referenced in the
      *> procedure division only by the USE statement, the WHEN phrase
      *> of a PERFORM statement, the CLOSE statement, or the OPEN
      *> statement with the OUTPUT or EXTEND phrase."
      *> RULE (13.4.5.3 SR8): no record description entries under the
      *> report FD - its lines come from the REPORT SECTION.
      *> The refused references are the negatives pb1171-*.
      *> cite.py --check 13.4.5.3 "The subject of a file description
      *>   entry that specifies a REPORT clause may be referenced in the
      *>   procedure division only by the USE statement" -> OK 9)
      *> Expected: the program compiles at every edition and runs to
      *> STOP RUN with no declarative entered (no I-O error occurs).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1171M.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "PB1171M.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD RPF REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01 W-TEXT PIC X(5) VALUE "HELLO".
       REPORT SECTION.
       RD RPT PAGE LIMIT 60.
       01 DL TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X(5) SOURCE W-TEXT.
       PROCEDURE DIVISION.
       DECLARATIVES.
       RPF-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON RPF.
       RPF-ERR-P.
           DISPLAY "RPF ERROR".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT RPF
           DISPLAY "OPENED"
           INITIATE RPT
           GENERATE DL
           MOVE "WORLD" TO W-TEXT
           GENERATE DL
           TERMINATE RPT
           CLOSE RPF
           DISPLAY "CLOSED " W-TEXT
           EXIT PROGRAM.
       END PROGRAM PB1171M.
