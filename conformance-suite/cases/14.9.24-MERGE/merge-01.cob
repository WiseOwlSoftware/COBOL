      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb6755-merge-giving-failed-write-leaves-open-2002
      *> rules: [GR-14.9.24.4-12]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB6755 - the implicit WRITE of a MERGE GIVING file fails (the merged records carry a duplicate prime key
      *> of an indexed GIVING file written in sequence) and no USE procedure applies: "otherwise the MERGE statement is
      *> terminated" (§2002:14.8.23.3 GR12b; §2014:14.9.23.3 GR12b, §2023:14.9.24.4 GR12b), and the remaining implicit
      *> functions, the as-if CLOSE (§2002:14.8.23.3 GR12c, §2023:14.9.24.4 GR12c) among them, are not performed
      *> (docs/conformance/3/D-SORT-IMPLICIT-TRANSFERS.md (d)), so the GIVING file is still OPEN and the program's own
      *> CLOSE succeeds. COBOL-85 has no such sentence: pb6755-merge-giving-failed-write-closes-85.
      *> Each leg can fail: a CLOSE answering 42 means the MERGE closed the file, against determination (d); the SORT
      *> GIVING that follows must open the closed file again, and its records (AA01, BB02) are what the READs return.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6755B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB6755B.tmp".
           SELECT F1 ASSIGN TO "PB6755B1.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IK.
           SELECT F2 ASSIGN TO "PB6755B2.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IK2.
           SELECT F3 ASSIGN TO "PB6755B3.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IK3 FILE STATUS IS S3.
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR.
           05  SK PIC XX.
           05  SV PIC XX.
       FD  F1.
       01  FR1.
           05  IK PIC XX.
           05  IV PIC XX.
       FD  F2.
       01  FR2.
           05  IK2 PIC XX.
           05  IV2 PIC XX.
       FD  F3.
       01  FR3.
           05  IK3 PIC XX.
           05  IV3 PIC XX.
       WORKING-STORAGE SECTION.
       01  S3 PIC XX.
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT F1.
           MOVE "AA01" TO FR1. WRITE FR1 INVALID KEY DISPLAY "IK".
           MOVE "BB02" TO FR1. WRITE FR1 INVALID KEY DISPLAY "IK".
           CLOSE F1.
           OPEN OUTPUT F2.
           MOVE "AA03" TO FR2. WRITE FR2 INVALID KEY DISPLAY "IK".
           MOVE "BB04" TO FR2. WRITE FR2 INVALID KEY DISPLAY "IK".
           CLOSE F2.
           MERGE SW ASCENDING KEY SK USING F1 F2 GIVING F3.
           CLOSE F3.
           DISPLAY "MERGE-LEFT-OPEN CLOSE S3=" S3.
           SORT SW ASCENDING KEY SK USING F1 GIVING F3.
           DISPLAY "SORT-GIVING S3=" S3.
           OPEN INPUT F3.
           DISPLAY "OPEN S3=" S3.
           READ F3 AT END DISPLAY "EOF".
           DISPLAY "F3-1=" FR3.
           READ F3 AT END DISPLAY "EOF".
           DISPLAY "F3-2=" FR3.
           CLOSE F3.
           GOBACK.
       END PROGRAM PB6755B.
      *>--- test
      *> id: l1c18_merge_assign_using_association
      *> rules: [GR-14.9.24.4-14]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.24.4 GR14 -> §2023:12.4.5.3 GR3b — a MERGE associates
      *> each USING/GIVING file with the physical file its ASSIGN USING
      *> data item names AT THE TIME THE MERGE EXECUTES.
      *>
      *> GR14: "Additional rules affecting the execution of the MERGE
      *> statement are given in 12.4.5, File control entry, General
      *> rules 3 and 4."
      *>   cite.py: OK  §2023:14.9.24.4 GR14  (General rules)
      *> 12.4.5.3 GR3: "The association occurs at the time of execution
      *> of an OPEN, SORT, or MERGE statement that referenced
      *> file-name-1"; b) "the file connector referenced by file-name-1
      *> is associated with a physical file identified by the content
      *> of the data item referenced by data-name-1 in the runtime
      *> element that executes the OPEN, SORT, or MERGE statement."
      *>   cite.py: OK  §2023:12.4.5.3 GR3  (General rules)
      *>   cite.py: OK  §2023:12.4.5.3 GR3b  (General rules)
      *> Closing sentence: "If the association cannot be made because
      *> the content of the data item referenced by data-name-1 is not
      *> consistent ..., the OPEN, SORT, or MERGE statement is
      *> unsuccessful."  GR4 leaves the content rules to the
      *> implementor: docs/CONFORMANCE.md DOC-A.1-73 (content that is
      *> empty after space removal names no physical file -> the
      *> association cannot be made -> '31', §2023:9.1.13.6 GR2).
      *> §2023:9.1.13.1: "control is transferred to the end of the statement
      *> that produced the fatal exception condition unless the rules
      *> for that statement define other behavior" (WiseOwl COBOL continues
      *> the run unit; CONFORMANCE.md, SORT/MERGE implicit transfers
      *> (a)).
      *>   cite.py: OK  §2023:9.1.13.1   (General)
      *>
      *> Setup (via CK, itself ASSIGN USING NC): l1c18ba.dat = AAA,
      *> l1c18bb.dat = BBB, l1c18bc.dat (I2's fixed file) = CCC.
      *> Derivation:
      *>  M1: N1 = "l1c18ba.dat", NG = "l1c18bo1.dat" at MERGE time ->
      *>      I1 reads AAA, I2 reads CCC, ascending -> GIVING file
      *>      l1c18bo1.dat holds AAA, CCC.  The implicit CLOSE of I1
      *>      (GR7 c) leaves S1 = "00".  Lines "M1 S1=00", "O AAA",
      *>      "O CCC".
      *>  M2: the SAME connectors, N1 = "l1c18bb.dat", NG =
      *>      "l1c18bo2.dat": association is redone at this MERGE, so
      *>      l1c18bo2.dat holds BBB, CCC (an association fixed at the
      *>      first MERGE would give AAA again / write l1c18bo1.dat).
      *>      Lines "M2 S1=00", "O BBB", "O CCC".  Reading l1c18bo1.dat
      *>      again afterwards still gives AAA, CCC: "P AAA", "P CCC".
      *>  M3: N1 = SPACES: the association cannot be made -> the as-if
      *>      OPEN of I1 is unsuccessful with '31' (DOC-A.1-73); the
      *>      USE procedure on I1 runs ("USE S1=31"); '31' is fatal so
      *>      control goes to the end of the MERGE: "M3 S1=31".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C18B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT I1 ASSIGN USING N1
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS S1.
           SELECT I2 ASSIGN TO "l1c18bc.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT GO1 ASSIGN USING NG
               ORGANIZATION IS SEQUENTIAL.
           SELECT CK ASSIGN USING NC
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS SC.
           SELECT SM ASSIGN TO "l1c18bs.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  I1.
       01  I1-REC        PIC X(3).
       FD  I2.
       01  I2-REC        PIC X(3).
       FD  GO1.
       01  GO1-REC       PIC X(3).
       FD  CK.
       01  CK-REC        PIC X(3).
       SD  SM.
       01  SM-REC        PIC X(3).
       WORKING-STORAGE SECTION.
       01  N1            PIC X(20).
       01  NG            PIC X(20).
       01  NC            PIC X(20).
       01  S1            PIC XX.
       01  SC            PIC XX.
       01  TAG           PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       I1-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON I1.
       I1-ERR-P.
           DISPLAY "USE S1=" S1.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE "l1c18ba.dat" TO NC.
           OPEN OUTPUT CK.
           MOVE "AAA" TO CK-REC.
           WRITE CK-REC.
           CLOSE CK.
           MOVE "l1c18bb.dat" TO NC.
           OPEN OUTPUT CK.
           MOVE "BBB" TO CK-REC.
           WRITE CK-REC.
           CLOSE CK.
           OPEN OUTPUT I2.
           MOVE "CCC" TO I2-REC.
           WRITE I2-REC.
           CLOSE I2.
           MOVE "l1c18ba.dat" TO N1.
           MOVE "l1c18bo1.dat" TO NG.
           MERGE SM ON ASCENDING KEY SM-REC
               USING I1 I2 GIVING GO1.
           DISPLAY "M1 S1=" S1.
           MOVE "l1c18bo1.dat" TO NC.
           MOVE "O" TO TAG.
           PERFORM SHOW-FILE.
           MOVE "l1c18bb.dat" TO N1.
           MOVE "l1c18bo2.dat" TO NG.
           MERGE SM ON ASCENDING KEY SM-REC
               USING I1 I2 GIVING GO1.
           DISPLAY "M2 S1=" S1.
           MOVE "l1c18bo2.dat" TO NC.
           PERFORM SHOW-FILE.
           MOVE "l1c18bo1.dat" TO NC.
           MOVE "P" TO TAG.
           PERFORM SHOW-FILE.
           MOVE SPACES TO N1.
           MOVE "l1c18bo3.dat" TO NG.
           MERGE SM ON ASCENDING KEY SM-REC
               USING I1 I2 GIVING GO1.
           DISPLAY "M3 S1=" S1.
           GOBACK.
       SHOW-FILE.
           OPEN INPUT CK.
           PERFORM UNTIL SC NOT = "00"
               READ CK
                   AT END CONTINUE
                   NOT AT END DISPLAY TAG " " CK-REC
               END-READ
           END-PERFORM.
           CLOSE CK.
       END PROGRAM L1C18B.
      *>--- test
      *> id: g2mrgs6-merge-sequence-closes-2023
      *> rules: [GR-14.9.24.4-6]
      *> accept: [2014, 2023]
      *> portable: unverified
      *>---
      *> §2023:14.9.24.4 GR6 -- USING records out of KEY order: "the
      *> EC-SORT-MERGE-SEQUENCE exception condition is set to exist,
      *> all files associated with the MERGE statement are closed, and
      *> the results of the merge operation are undefined."
      *> Checking is enabled, so the fatal
      *> condition runs the USE procedure; the
      *> procedure ends with RESUME AT NEXT STATEMENT, so it does not
      *> complete normally and control goes to
      *> the end of the MERGE. The MERGE has
      *> GIVING, so the statement that raised the condition is the
      *> MERGE itself. Every file associated with the MERGE (M-A, M-B,
      *> G-OUT) is then closed: a CLOSE of each is attempted for a
      *> file connector not in an open mode, I-O status 42
      *> (§2023:14.9.6.4 GR1), EC-I-O-LOGIC-ERROR, whose USE procedure
      *> also resumes at the next statement. The merged result
      *> (G-OUT's content) is undefined and is not shown.
      *> Leg 2 repeats the MERGE with an OUTPUT PROCEDURE in place of
      *> GIVING: GR6 makes no exception for it, so M-A and M-B are
      *> again closed (42); OUT-C is never reached by RETURN data that
      *> matters (results undefined) and prints nothing.
      *> Derived output, per leg (G = GIVING, O = OUTPUT PROCEDURE):
      *>   SM=EC-SORT-MERGE-SEQUENCE (31-character value, §2023:15.33)
      *>   AFTER-x
      *>   IO=EC-I-O-LOGIC-ERROR / MAS=42
      *>   IO=EC-I-O-LOGIC-ERROR / MBS=42
      *>   (leg G only) IO=EC-I-O-LOGIC-ERROR / GOS=42
      *> A MERGE that raised nothing would print no SM= line; one that
      *> left any of its files open would print 00 for that file and
      *> no IO= line before it.
       >>TURN EC-SORT-MERGE-SEQUENCE EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2MRGS6B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT M-A ASSIGN TO "g2mrgs6xa.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS MAS.
           SELECT M-B ASSIGN TO "g2mrgs6xb.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS MBS.
           SELECT G-OUT ASSIGN TO "g2mrgs6xg.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS GOS.
           SELECT S2 ASSIGN TO "g2mrgs6xs.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  M-A.
       01  A-REC         PIC X(3).
       FD  M-B.
       01  B-REC         PIC X(3).
       FD  G-OUT.
       01  G-REC         PIC X(3).
       SD  S2.
       01  S2-REC        PIC X(3).
       WORKING-STORAGE SECTION.
       01  MAS           PIC XX.
       01  MBS           PIC XX.
       01  GOS           PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SM SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-SEQUENCE.
       D-SM-P.
           DISPLAY "SM=" FUNCTION EXCEPTION-STATUS.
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
           MERGE S2 ON ASCENDING KEY S2-REC
               USING M-A M-B GIVING G-OUT.
           DISPLAY "AFTER-G".
           CLOSE M-A.
           DISPLAY "MAS=" MAS.
           CLOSE M-B.
           DISPLAY "MBS=" MBS.
           CLOSE G-OUT.
           DISPLAY "GOS=" GOS.
           MERGE S2 ON ASCENDING KEY S2-REC
               USING M-A M-B OUTPUT PROCEDURE IS OUT-C.
           DISPLAY "AFTER-O".
           CLOSE M-A.
           DISPLAY "MAS=" MAS.
           CLOSE M-B.
           DISPLAY "MBS=" MBS.
           GOBACK.
       OUT-C.
           CONTINUE.
       END PROGRAM G2MRGS6B.
      *>--- test
      *> id: pb2700_sort_merge_missing_using_covered
      *> rules: [GR-14.9.24.4-7, GR-14.9.40.4-12, DOC-A.1-103]
      *> accept: [85]
      *> portable: unverified
      *>---
      * kb/Work PB2700 - a SORT or MERGE whose USING file is missing,
      * when the program IS equipped to see the failure (a FILE STATUS
      * clause, or a USE procedure that applies).  The uncovered arm -
      * no FILE STATUS, no USE - ends the run unit, which no golden can
      * witness (the corpus requires exit 0): it is witnessed by
      * DocA1Item103WitnessTests (the SORT/MERGE implicit-OPEN cases).
      *
      * 9.1.13.6 5): "I-O status = 35. A permanent error exists because
      *   an OPEN statement with the INPUT ... phrase is attempted on a
      *   file that is not described as optional and the physical file
      *   is not present."  (cite.py: OK 9.1.13.6 5))  A status that
      *   begins with 3 is FATAL (9.1.13.1).
      * 14.9.40.4 12) a) / 14.9.24.4 7) a): the USING file is initiated
      *   "as if an OPEN statement with the INPUT phrase ... had been
      *   executed"; both rules name only a NONFATAL status of the OPEN.
      *   (cite.py: OK 14.9.40.4 12); OK 14.9.24.4 7) a))
      * 9.1.13.1: "The implementor may either continue or terminate the
      *   execution of the run unit. If the implementor chooses to
      *   continue execution of the run unit, control is transferred to
      *   the end of the statement that produced the fatal exception
      *   condition".  (cite.py: OK 9.1.13.1)  docs/CONFORMANCE.md
      *   DOC-A.1-103: continue when a FILE STATUS clause or a USE
      *   procedure covers the status.  So every leg below continues
      *   past its SORT/MERGE, the statement having ended at the failed
      *   OPEN: no record is released, the output procedure never runs
      *   (no IN-OP line), and no implicit CLOSE overwrites the status.
      *
      *   L1  SORT USING MISS-S (FILE STATUS) - MS-ST shows the 35.
      *   L2  SORT USING MISS-U (USE procedure) - the USE runs, then the
      *       statement ends.
      *   L3  MERGE USING MISS-S MISS-U - the FIRST file's OPEN ends the
      *       MERGE: MISS-U is never opened, so its USE does not run.
      *   L4  MERGE USING MISS-U MISS-S - the USE runs for MISS-U; the
      *       MERGE ends there, so MS-ST still holds L3's 35.
      * A leg fails if its SORT/MERGE terminates the run unit (no more
      * lines), runs the output procedure (an IN-OP line), or lets an
      * implicit CLOSE overwrite the status (00 / 42).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2700CV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MISS-S ASSIGN TO "pb2700-never-written-s.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS MS-ST.
           SELECT MISS-U ASSIGN TO "pb2700-never-written-u.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SW ASSIGN TO "pb2700w.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD MISS-S.
       01 MS-REC PIC X(4).
       FD MISS-U.
       01 MU-REC PIC X(4).
       SD SW.
       01 SW-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 MS-ST PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-U SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON MISS-U.
       D-U-P.
           DISPLAY "USE MISS-U".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           SORT SW ON ASCENDING KEY SW-REC
               USING MISS-S OUTPUT PROCEDURE IS OP-S.
           DISPLAY "L1-AFTER=" MS-ST.
           SORT SW ON ASCENDING KEY SW-REC
               USING MISS-U OUTPUT PROCEDURE IS OP-S.
           DISPLAY "L2-AFTER".
           MOVE SPACES TO MS-ST.
           MERGE SW ON ASCENDING KEY SW-REC
               USING MISS-S MISS-U OUTPUT PROCEDURE IS OP-S.
           DISPLAY "L3-AFTER=" MS-ST.
           MERGE SW ON ASCENDING KEY SW-REC
               USING MISS-U MISS-S OUTPUT PROCEDURE IS OP-S.
           DISPLAY "L4-AFTER=" MS-ST.
           EXIT PROGRAM.
       OP-S SECTION.
       OP-P.
           DISPLAY "IN-OP".
       END PROGRAM PB2700CV.
      *>--- test
      *> id: pb994-merge-giving-indexed-first-key-descending
      *> rules: [SR-14.9.24.3-10]
      *> portable: unverified
      *>---
      *> kb/Work PB994 - MERGE GIVING AN INDEXED FILE WITH A DESCENDING FIRST KEY IS REFUSED BY SR10.
      *>   cite.py --check 14.9.24.3 "If file-name-4 references an indexed file, the first specification of data-name-1
      *>     shall be associated with an ASCENDING phrase and the data item referenced by that data-name-1 shall occupy
      *>     the same byte positions in its record as the data item associated with the prime record key for that file."
      *>     -> OK §2023:14.9.24.3 SR10
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB994C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB994C.tmp".
           SELECT F1 ASSIGN TO "PB994C1.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IK.
           SELECT F2 ASSIGN TO "PB994C2.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IK2.
           SELECT R1 ASSIGN TO "PB994C3.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 SK PIC XX.
          05 SV PIC XX.
       FD F1.
       01 FR1.
          05 IK PIC XX.
          05 IV PIC XX.
       FD F2.
       01 FR2.
          05 IK2 PIC XX.
          05 IV2 PIC XX.
       FD R1.
       01 RR1 PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK PIC 99.
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           MERGE SW DESCENDING KEY SK USING F2 R1 GIVING F1
           STOP RUN.
      *>--- test
      *> id: pb1139_same_clauses_legal
      *> rules: [SR-14.9.24.3-11, SR-14.9.40.3-10]
      *> accept: [85, 2002]
      *> portable: unverified
      *>---
      *> kb/Work PB1139 - THE LEGAL SPELLINGS NEXT TO THE SAME-CLAUSE RULES COMPILE (compile-only; the refusals are the
      *> negatives pb1139-sort-same-sort-area, -sort-giving-same-area, -merge-same-area, -merge-same-record-area).
      *>   cite.py --check 14.9.24.3 "The only file-names in a MERGE statement that may be specified in the same SAME
      *>     RECORD AREA clause are those associated with the GIVING phrase." -> OK §2023:14.9.24.3 SR11
      *>   cite.py --check 14.9.40.3 "No pair of file-names in the same SORT statement may be specified in the same
      *>     SAME SORT AREA or SAME SORT-MERGE AREA clause." -> OK §2023:14.9.40.3 SR10
      *> LEGAL: (1) a MERGE whose two GIVING files share a record area; (2) a SORT whose USING and GIVING files share
      *> a record area (SR10 bars SAME SORT AREA / SAME SORT-MERGE AREA pairs and SAME AREA among GIVING files, not
      *> SAME RECORD AREA); (3) a SAME SORT AREA clause naming only ONE of the SORT's file-names (F5 is not in either
      *> statement) - the rule is about a PAIR OF THE STATEMENT'S file-names.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1139OK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "pb1139ok.tmp".
           SELECT F1 ASSIGN TO "pb1139ok1.dat".
           SELECT F2 ASSIGN TO "pb1139ok2.dat".
           SELECT F3 ASSIGN TO "pb1139ok3.dat".
           SELECT F4 ASSIGN TO "pb1139ok4.dat".
           SELECT F5 ASSIGN TO "pb1139ok5.dat".
       I-O-CONTROL.
           SAME RECORD AREA FOR F2 F3
           SAME SORT AREA FOR SW F5.
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 SK PIC X(4).
       FD F1.
       01 R1 PIC X(4).
       FD F2.
       01 R2 PIC X(4).
       FD F3.
       01 R3 PIC X(4).
       FD F4.
       01 R4 PIC X(4).
       FD F5.
       01 R5 PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           MERGE SW ASCENDING KEY SK USING F1 F4 GIVING F2 F3
           SORT SW ASCENDING KEY SK USING F2 GIVING F3
           DISPLAY "OK"
           EXIT PROGRAM.
       END PROGRAM PB1139OK.
      *>--- test
      *> id: pb994_sort_merge_keyed_using_giving
      *> rules: [SR-14.9.24.3-13, GR-14.9.24.4-12, SR-14.9.40.3-9, SR-14.9.40.3-12, GR-14.9.40.4-15, FMT-14.9.40.2, 1985-SR-XI.4.4.3-8]
      *> accept: [85]
      *>---
      *> kb/Work PB994 - SORT AND MERGE USE AND GIVE RELATIVE AND INDEXED FILES.
      *>   cite.py --check 14.9.40.3 "If file-name-2 references a relative or an indexed file, its access mode shall
      *>     be sequential or dynamic." -> OK §2023:14.9.40.3 SR12  (the keyed files are legal operands)
      *>   cite.py --check 14.9.40.4 "For a relative file, the relative key data item for the first record returned
      *>     has the value 1; for the second record returned, the value 2; etc." -> OK §2023:14.9.40.4 GR15
      *>   cite.py --check 14.9.40.3 "If file-name-3 references an indexed file, the first specification of
      *>     data-name-1 shall be associated with an ASCENDING phrase and the data item referenced by that data-name-1
      *>     shall begin at the same byte location within its record and occupy the same number of bytes as the prime
      *>     record key for that file." -> OK §2023:14.9.40.3 SR9
      *> The binder used to refuse every relative or indexed USING / GIVING file as "the G5 keyed slice". IXF and RLG are
      *> ACCESS DYNAMIC and RLF, IXH and RLH SEQUENTIAL: both modes SR12 admits for a USING file, in both roles.
      *> WHY EACH LEG CAN FAIL (expected values derived from the rules):
      *>   1  SORT ASCENDING KEY SK USING RLF GIVING IXF. RLF's records, read as if READ NEXT (GR12 b), come in
      *>      ascending relative record number: C3xx, A1yy, B2zz. IXF's prime key IK is bytes 1-2, the same bytes as
      *>      SK, and the first key is ASCENDING (SR9), so the records are written in prime-key order and a sequential
      *>      read of IXF returns A1yy, B2zz, C3xx.
      *>   2  SORT DESCENDING KEY SK USING IXF GIVING RLG. IXF is read in prime-key order (GR12 b, §2023:12.4.5.5.3 GR2c;
      *>      the sorted order is C3xx, B2zz, A1yy, and RLG (ACCESS DYNAMIC) receives them as relative records 1, 2,
      *>      3 (GR15 b): REL  1 C3xx, REL  2 B2zz, REL  3 A1yy, and after the statement the relative key data item
      *>      "indicates the last record returned": RK2 = 3.
      *>   3  MERGE ASCENDING KEY SK USING IXF IXH GIVING RLH (RLH ACCESS SEQUENTIAL). IXH holds A2aa and D4dd, so
      *>      the merged order is A1yy, A2aa, B2zz, C3xx, D4dd, written as relative records 1..5 (GR12 b), and RK3
      *>      reads 5.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB994KEY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "pb994key.tmp".
           SELECT RLF ASSIGN TO "pb994rl1.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RK.
           SELECT IXF ASSIGN TO "pb994ix1.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS IK.
           SELECT IXH ASSIGN TO "pb994ix2.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IK2.
           SELECT RLG ASSIGN TO "pb994rl2.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK2.
           SELECT RLH ASSIGN TO "pb994rl3.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RK3.
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 SK PIC XX.
          05 SV PIC XX.
       FD RLF.
       01 RR PIC X(4).
       FD IXF.
       01 IXR.
          05 IK PIC XX.
          05 IV PIC XX.
       FD IXH.
       01 IXR2.
          05 IK2 PIC XX.
          05 IV2 PIC XX.
       FD RLG.
       01 R2R PIC X(4).
       FD RLH.
       01 R3R PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK PIC 99.
       01 RK2 PIC 99.
       01 RK3 PIC 99.
       01 EOF-FLAG PIC X VALUE "N".
       01  RK2-E PIC Z9.
       01  RK3-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RLF
           MOVE "C3xx" TO RR
           WRITE RR INVALID KEY CONTINUE END-WRITE
           MOVE "A1yy" TO RR
           WRITE RR INVALID KEY CONTINUE END-WRITE
           MOVE "B2zz" TO RR
           WRITE RR INVALID KEY CONTINUE END-WRITE
           CLOSE RLF
           SORT SW ASCENDING KEY SK USING RLF GIVING IXF
           OPEN INPUT IXF
           READ IXF NEXT RECORD AT END MOVE "Y" TO EOF-FLAG END-READ
           PERFORM UNTIL EOF-FLAG = "Y"
               DISPLAY "1 IX " IXR
               READ IXF NEXT RECORD AT END MOVE "Y" TO EOF-FLAG END-READ
           END-PERFORM
           CLOSE IXF
           SORT SW DESCENDING KEY SK USING IXF GIVING RLG
           MOVE RK2 TO RK2-E
           DISPLAY "2 RK2 " RK2-E
           MOVE "N" TO EOF-FLAG
           OPEN INPUT RLG
           READ RLG NEXT RECORD AT END MOVE "Y" TO EOF-FLAG END-READ
           PERFORM UNTIL EOF-FLAG = "Y"
               MOVE RK2 TO RK2-E
               DISPLAY "2 REL " RK2-E " " R2R
               READ RLG NEXT RECORD AT END MOVE "Y" TO EOF-FLAG END-READ
           END-PERFORM
           CLOSE RLG
           OPEN OUTPUT IXH
           MOVE "A2aa" TO IXR2
           WRITE IXR2 INVALID KEY CONTINUE END-WRITE
           MOVE "D4dd" TO IXR2
           WRITE IXR2 INVALID KEY CONTINUE END-WRITE
           CLOSE IXH
           MERGE SW ASCENDING KEY SK USING IXF IXH GIVING RLH
           MOVE RK3 TO RK3-E
           DISPLAY "3 RK3 " RK3-E
           MOVE "N" TO EOF-FLAG
           OPEN INPUT RLH
           READ RLH NEXT RECORD AT END MOVE "Y" TO EOF-FLAG END-READ
           PERFORM UNTIL EOF-FLAG = "Y"
               MOVE RK3 TO RK3-E
               DISPLAY "3 REL " RK3-E " " R3R
               READ RLH NEXT RECORD AT END MOVE "Y" TO EOF-FLAG END-READ
           END-PERFORM
           CLOSE RLH
           EXIT PROGRAM.
       END PROGRAM PB994KEY.
      *>--- test
      *> id: l1c18-merge-file-not-sort-merge
      *> rules: [SR-14.9.24.3-2]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.24.3 SR2 — MERGE file-name-1 described by an
      *> ordinary FD (not a sort-merge file description entry).
      *> Rule: "File-name-1 shall be described in a sort-merge file
      *> description entry in the data division."
      *> cite.py: OK  §2023:14.9.24.3 SR2  (Syntax rules)
      *> F3 is a sequential FD; its key F3-REC is in F3's record
      *> (SR4 a) satisfied), F1/F2/FO are ordinary FDs as SR9 wants,
      *> no name repeats (SR7), so only SR2 is violated.  Diagnostic
      *> COBOL1757 with the MERGE sort-merge message head.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C18C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "l1c18c1.dat".
           SELECT F2 ASSIGN TO "l1c18c2.dat".
           SELECT F3 ASSIGN TO "l1c18c3.dat".
           SELECT FO ASSIGN TO "l1c18co.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC        PIC X(5).
       FD  F2.
       01  F2-REC        PIC X(5).
       FD  F3.
       01  F3-REC        PIC X(5).
       FD  FO.
       01  FO-REC        PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           MERGE F3 ON ASCENDING KEY F3-REC
               USING F1 F2 GIVING FO.
           STOP RUN.
      *>--- test
      *> id: pb995_sort_merge_record_size_ranges
      *> rules: [SR-14.9.24.3-3, SR-14.9.24.3-12, SR-14.9.40.3-5, SR-14.9.40.3-11, 1985-SR-XI.4.1.3-3, 1985-SR-XI.4.1.3-11, 1985-SR-XI.4.4.3-3]
      *> accept: [85]
      *>---
      *> kb/Work PB995 - THE RECORD SIZES OF A SORT-MERGE FILE AND OF THE FILES OF ITS USING AND GIVING PHRASES.
      *>   cite.py --check 14.9.40.3 "If the USING phrase is specified and the file description entry for file-name-1
      *>     describes variable-length records, the file description entry for file-name-2 shall describe neither
      *>     records smaller than the smallest record nor larger than the largest record described for file-name-1.
      *>     If the file description entry for file-name-1 describes fixed-length records, the file description entry
      *>     for file-name-2 shall not describe a record that is larger than the record described for file-name-1."
      *>     -> OK §2023:14.9.40.3 SR5
      *>   cite.py --check 14.9.40.3 "If the GIVING phrase is specified and the file description entry for
      *>     file-name-3 describes variable-length records, the file description entry for file-name-1 shall describe
      *>     neither records smaller than the smallest record nor larger than the largest record described for
      *>     file-name-3. If the file description entry for file-name-3 describes fixed-length records, the file
      *>     description entry for file-name-1 shall not describe a record that is larger than the record described
      *>     for file-name-3." -> OK §2023:14.9.40.3 SR11
      *>   cite.py --check 14.9.24.3 "If the file description entry for file-name-1 describes variable-length records,
      *>     the file description entry for file-name-2 or file-name-3 shall describe neither records smaller than the
      *>     smallest record nor larger than the largest record described for file-name-1." -> OK §2023:14.9.24.3 SR3
      *>   cite.py --check 14.9.24.3 "If the GIVING phrase is specified and the file description entry for file-name-4
      *>     describes variable-length records, the file description entry for file-name-1 shall describe neither
      *>     records smaller than the smallest record nor larger than the largest record described for file-name-4."
      *>     -> OK §2023:14.9.24.3 SR12
      *> Every statement below sits on the LEGAL side of each rule, at the edge where the rule stops: a fixed-length file
      *> may be bounded by a LARGER or an EQUAL record (the rule only forbids larger), and a variable-length file's range
      *> may equal or contain the other's. The refusals are negative/pb995-sort-merge-record-size-*.
      *> WHY EACH LEG CAN FAIL (expected values derived from the rules, not copied from a run):
      *>   1  SORT USING a fixed 4-byte file, SD fixed 6, GIVING a fixed 8-byte file. SR5: the 4-byte USING record is
      *>      not larger than the SD's 6. SR11: the SD's 6-byte record is not larger than the GIVING file's 8. Sorted
      *>      ascending the keys read AAAA, BBBB, CCCC, DDDD (each GIVING record is its key and four spaces).
      *>   2  SORT with a variable SD of 2 TO 6 bytes, USING a variable file of 3 TO 5 (inside 2..6: SR5), GIVING a
      *>      variable file of 1 TO 8 (2..6 inside 1..8: SR11). The USING file holds "EEE", "BBBBB", "CCC", and the
      *>      SD key is the first two bytes, so the output reads BBBBB (5 bytes), CCC (3), EEE (3). The first three
      *>      bytes of each record and its length are displayed (a record is only its own length long).
      *>   3  MERGE USING two fixed 5-byte files, SD fixed 5, GIVING a variable file of 4 TO 6 (the range holds the SD's
      *>      record). USING files of EQUAL size to the SD are legal (MERGE SR3 forbids only a LARGER record), and the
      *>      GIVING range 4..6 contains 5 (SR12). The merged order is AA111, BB222, CC333, DD444.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB995OK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW1 ASSIGN TO "pb995a.tmp".
           SELECT IN1 ASSIGN TO "pb995i1.dat" ORGANIZATION SEQUENTIAL.
           SELECT OU1 ASSIGN TO "pb995o1.dat" ORGANIZATION SEQUENTIAL.
           SELECT SW2 ASSIGN TO "pb995b.tmp".
           SELECT IN2 ASSIGN TO "pb995i2.dat" ORGANIZATION SEQUENTIAL.
           SELECT OU2 ASSIGN TO "pb995o2.dat" ORGANIZATION SEQUENTIAL.
           SELECT SW3 ASSIGN TO "pb995c.tmp".
           SELECT MA ASSIGN TO "pb995m1.dat" ORGANIZATION SEQUENTIAL.
           SELECT MB ASSIGN TO "pb995m2.dat" ORGANIZATION SEQUENTIAL.
           SELECT MO ASSIGN TO "pb995mo.dat" ORGANIZATION SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       SD SW1.
       01 S1R.
          05 S1K PIC X(4).
          05 S1F PIC X(2).
       FD IN1.
       01 I1R PIC X(4).
       FD OU1.
       01 O1R PIC X(8).
       SD SW2
           RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS.
       01 S2R.
          05 S2K PIC XX.
          05 S2F PIC X(4).
       FD IN2
           RECORD IS VARYING IN SIZE FROM 3 TO 5 CHARACTERS
           DEPENDING ON L2I.
       01 I2R PIC X(5).
       FD OU2
           RECORD IS VARYING IN SIZE FROM 1 TO 8 CHARACTERS
           DEPENDING ON L2O.
       01 O2R.
          05 O2A PIC X(3).
          05 O2B PIC X(5).
       SD SW3.
       01 S3R.
          05 S3K PIC XX.
          05 S3F PIC X(3).
       FD MA.
       01 MAR PIC X(5).
       FD MB.
       01 MBR PIC X(5).
       FD MO
           RECORD IS VARYING IN SIZE FROM 4 TO 6 CHARACTERS
           DEPENDING ON L3.
       01 MOR PIC X(5).
       WORKING-STORAGE SECTION.
       01 L2I PIC 99.
       01 L2O PIC 99.
       01 L3 PIC 99.
       01  L2O-E PIC Z9.
       01  L3-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT IN1
           MOVE "DDDD" TO I1R WRITE I1R
           MOVE "AAAA" TO I1R WRITE I1R
           MOVE "CCCC" TO I1R WRITE I1R
           MOVE "BBBB" TO I1R WRITE I1R
           CLOSE IN1
           SORT SW1 ASCENDING KEY S1K USING IN1 GIVING OU1
           OPEN INPUT OU1
           PERFORM 4 TIMES
               READ OU1 AT END CONTINUE END-READ
               DISPLAY "1 [" O1R "]"
           END-PERFORM
           CLOSE OU1

           OPEN OUTPUT IN2
           MOVE 3 TO L2I MOVE "EEE" TO I2R WRITE I2R
           MOVE 5 TO L2I MOVE "BBBBB" TO I2R WRITE I2R
           MOVE 3 TO L2I MOVE "CCC" TO I2R WRITE I2R
           CLOSE IN2
           SORT SW2 ASCENDING KEY S2K USING IN2 GIVING OU2
           OPEN INPUT OU2
           PERFORM 3 TIMES
               READ OU2 AT END CONTINUE END-READ
               MOVE L2O TO L2O-E
               DISPLAY "2 [" O2A "] " L2O-E
           END-PERFORM
           CLOSE OU2

           OPEN OUTPUT MA
           MOVE "AA111" TO MAR WRITE MAR
           MOVE "CC333" TO MAR WRITE MAR
           CLOSE MA
           OPEN OUTPUT MB
           MOVE "BB222" TO MBR WRITE MBR
           MOVE "DD444" TO MBR WRITE MBR
           CLOSE MB
           MERGE SW3 ASCENDING KEY S3K USING MA MB GIVING MO
           OPEN INPUT MO
           PERFORM 4 TIMES
               READ MO AT END CONTINUE END-READ
               MOVE L3 TO L3-E
               DISPLAY "3 [" MOR "] " L3-E
           END-PERFORM
           CLOSE MO
           EXIT PROGRAM.
       END PROGRAM PB995OK.
      *>--- test
      *> id: pb1173_sort_key_second_record
      *> rules: [SR-14.9.24.3-4, SR-14.9.40.3-6, 1985-SR-XI.4.1.3-4]
      *> accept: [85]
      *>---
      *> kb/Work PB1173 — A FILE SORT KEY DESCRIBED IN ONLY ONE OF THE SD'S RECORD DESCRIPTIONS IS THE SAME BYTE POSITIONS
      *> IN EVERY RECORD OF THE FILE.
      *>   cite.py --check 14.9.40.3 "The same byte positions that are referenced by a key data-name in one record
      *>     description entry are taken as the key in all records of the file." -> OK §2023:14.9.40.3 SR6e
      *> SA is the 3-byte record the program releases; SK is described only under SB, the SD's SECOND 01, at bytes 2-3
      *> of its record. Both 01s are one area (§2023:13.18.33.4 GR3), so SK's bytes 2-3 are the key of every record,
      *> including the SA records released here. The ordering this derives: "a30" "b10" "c20" order on bytes 2-3
      *> ("30" "10" "20"), so the sorted output is b10, c20, a30; a sort on the FIRST byte would return a30, b10, c20
      *> and a sort that took SK at offset 0 would compare bytes 1-2 ("a3" "b1" "c2") and return the same, so the
      *> expected order can only come from the same-byte-positions rule.
      *> This statement is a COBOL-85 file SORT, so the golden runs at the 85 edition.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1173SR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "pb1173sr.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SA PIC X(3).
       01 SB.
          05 FILLER PIC X.
          05 SK PIC X(2).
       WORKING-STORAGE SECTION.
       01 EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-SECTION SECTION.
       MAIN.
           SORT SW ASCENDING KEY SK
               INPUT PROCEDURE IS LOAD
               OUTPUT PROCEDURE IS SHOW
           EXIT PROGRAM.
       LOAD SECTION.
       L1.
           MOVE "a30" TO SA
           RELEASE SA
           MOVE "b10" TO SA
           RELEASE SA
           MOVE "c20" TO SA
           RELEASE SA.
       SHOW SECTION.
       S1.
           RETURN SW AT END MOVE "Y" TO EOF-FLAG END-RETURN
           PERFORM UNTIL EOF-FLAG = "Y"
               DISPLAY SA
               RETURN SW AT END MOVE "Y" TO EOF-FLAG END-RETURN
           END-PERFORM.
       END PROGRAM PB1173SR.
      *>--- test
      *> id: l1c18-merge-collating-alnum-is-national
      *> rules: [SR-14.9.24.3-5]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.24.3 SR5 — MERGE COLLATING SEQUENCE IS NN where
      *> alphabet-name-1 NN is a FOR NATIONAL alphabet.
      *> Rule: "Alphabet-name-1 shall reference an alphabet that
      *> defines an alphanumeric collating sequence."
      *> cite.py: OK  §2023:14.9.24.3 SR5  (Syntax rules)
      *> NN is declared (ALPHABET NN FOR NATIONAL IS NATIVE, a national
      *> collating sequence), so the name resolves; it is the wrong
      *> class for the alphabet-name-1 position.  A FOR NATIONAL
      *> alphabet exists only from COBOL 2002, hence 2002 and later.
      *> Diagnostic COBOL5989 with the alphabet-name-1 message head
      *> (the message's trailing clause reference is not asserted).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C18D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NN FOR NATIONAL IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "l1c18d1.dat".
           SELECT F2 ASSIGN TO "l1c18d2.dat".
           SELECT FO ASSIGN TO "l1c18do.dat".
           SELECT SM ASSIGN TO "l1c18ds.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC        PIC X(5).
       FD  F2.
       01  F2-REC        PIC X(5).
       FD  FO.
       01  FO-REC        PIC X(5).
       SD  SM.
       01  SM-REC        PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           MERGE SM ON ASCENDING KEY SM-REC
               COLLATING SEQUENCE IS NN
               USING F1 F2 GIVING FO.
           STOP RUN.
      *>--- test
      *> id: l1c18-merge-collating-national-is-alnum
      *> rules: [SR-14.9.24.3-6]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.24.3 SR6 — MERGE COLLATING SEQUENCE IS AA AB where
      *> alphabet-name-2 AB is an ALPHANUMERIC alphabet.
      *> Rule: "Alphabet-name-2 shall reference an alphabet that
      *> defines a national collating sequence."
      *> cite.py: OK  §2023:14.9.24.3 SR6  (Syntax rules)
      *> AA (alphabet-name-1) is an alphanumeric alphabet, so SR5 holds;
      *> AB is declared but alphanumeric, the wrong class for the
      *> alphabet-name-2 position.  alphabet-name-2 exists only from
      *> COBOL 2002 (below that the form itself is refused for another
      *> reason), hence 2002 and later.  Diagnostic COBOL5989 with
      *> the alphabet-name-2 message head.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C18E.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AA IS NATIVE
           ALPHABET AB IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "l1c18e1.dat".
           SELECT F2 ASSIGN TO "l1c18e2.dat".
           SELECT FO ASSIGN TO "l1c18eo.dat".
           SELECT SM ASSIGN TO "l1c18es.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC        PIC X(5).
       FD  F2.
       01  F2-REC        PIC X(5).
       FD  FO.
       01  FO-REC        PIC X(5).
       SD  SM.
       01  SM-REC        PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           MERGE SM ON ASCENDING KEY SM-REC
               COLLATING SEQUENCE IS AA AB
               USING F1 F2 GIVING FO.
           STOP RUN.
