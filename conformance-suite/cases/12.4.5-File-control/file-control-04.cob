      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb6993_assign_using_subscripted
      *> rules: [SR-12.4.5.2-7, GR-12.4.5.3-3, SR-8.4.2.3.3-5]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB6984, PB6993 - the ASSIGN clause's USING data-name-1
      *> takes a subscript at every edition that has the phrase.
      *> A data-name-n operand is "User-defined word, including
      *> qualification and subscripting if needed".
      *>   cite.py: OK  §2023:5.2.4
      *>   cite.py: OK  §2002:5.1.3 (the same words, "subscription")
      *> The 2014 and 2023 texts print one rule on the operand, and it
      *> refuses no subscript: "Data-name-1 shall reference an
      *> alphanumeric data item and shall not be subordinate to the file
      *> description entry for file-name-1."
      *>   cite.py: OK  §2023:12.4.5.2 SR7
      *>   cite.py: OK  §2014:12.4.4.2 SR7
      *> At 2002 the rule is "Data-name-1 may be qualified."
      *>   cite.py: OK  §2002:12.3.4.2 SR8
      *> A table element reference shall be subscripted.
      *>   cite.py: OK  §2023:8.4.2.3.3 SR5
      *> The subscripts are integer literals (docs/conformance,
      *> D-CLAUSE-SUBSCRIPT).
      *>
      *> Derived: OUT-F is associated with the content of F-NAME (2),
      *> "P6993A2.DAT", at its OPEN (§2023:12.4.5.3 GR3b). The record
      *> written there is read back through IN-F, assigned to the
      *> literal "P6993A2.DAT": status "00" and the record "SECOND". An
      *> association with F-NAME (1) would have written "P6993A1.DAT",
      *> and the OPEN INPUT of IN-F would then fail with status "35".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6993AU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-F ASSIGN USING F-NAME (2)
               ORGANIZATION IS SEQUENTIAL.
           SELECT IN-F ASSIGN TO "P6993A2.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS IN-FS.
       DATA DIVISION.
       FILE SECTION.
       FD OUT-F.
       01 OUT-R PIC X(6).
       FD IN-F.
       01 IN-R PIC X(6).
       WORKING-STORAGE SECTION.
       01 IN-FS PIC XX.
       01 NAMES.
          05 F-NAME PIC X(11) OCCURS 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "P6993A1.DAT" TO F-NAME (1)
           MOVE "P6993A2.DAT" TO F-NAME (2)
           OPEN OUTPUT OUT-F
           MOVE "SECOND" TO OUT-R
           WRITE OUT-R
           CLOSE OUT-F
           OPEN INPUT IN-F
           DISPLAY "OPEN " IN-FS
           IF IN-FS = "00"
               READ IN-F
                   AT END DISPLAY "NO RECORD"
               END-READ
               DISPLAY "READ " IN-FS " " IN-R
               CLOSE IN-F
           END-IF
           GOBACK.
       END PROGRAM PB6993AU.
      *>--- test
      *> id: pb6993_assign_using_subscript_out_of_range
      *> rules: [SR-12.4.5.2-7, GR-8.4.2.3.4-2]
      *> portable: unverified
      *>---
      *> kb/Work PB6993 - the ASSIGN USING subscript is the literal 3 on a
      *> table of 2 occurrences. "The highest permissible occurrence
      *> number for any given dimension of a fixed-capacity or
      *> occurs-depending table is the maximum number of occurrences".
      *>   cite.py: OK  §2023:8.4.2.3.4 GR2
      *> A literal subscript is known at compile time, so the reference
      *> is refused there (docs/conformance, D-CLAUSE-SUBSCRIPT),
      *> COBOL7355.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6993N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-F ASSIGN USING F-NAME (3)
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD OUT-F.
       01 OUT-R PIC X(6).
       WORKING-STORAGE SECTION.
       01 NAMES.
          05 F-NAME PIC X(11) OCCURS 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: pb6993_assign_using_subscript_non_table
      *> rules: [SR-12.4.5.2-7, SR-8.4.2.3.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB6993 - the ASSIGN USING operand F-NAME is subscripted
      *> but neither it nor an item it is subordinate to has an OCCURS
      *> clause. "If a subscript is specified, the data description
      *> entry describing qualified-data-name-1 [...] shall contain an
      *> OCCURS clause or shall be subordinate to a data description
      *> entry that contains an OCCURS clause."
      *>   cite.py: OK  §2023:8.4.2.3.3 SR2
      *> COBOL2096.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6993N3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-F ASSIGN USING F-NAME (1)
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD OUT-F.
       01 OUT-R PIC X(6).
       WORKING-STORAGE SECTION.
       01 F-NAME PIC X(11).
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: pb6993_assign_using_table_unsubscripted
      *> rules: [SR-12.4.5.2-7, SR-8.4.2.3.3-5]
      *> portable: unverified
      *>---
      *> kb/Work PB6993 - ASSIGN USING names a table element with no
      *> subscript. "Each table element reference shall be subscripted
      *> except when such reference appears" in seven contexts, none of
      *> them the ASSIGN clause.
      *>   cite.py: OK  §2023:8.4.2.3.3 SR5
      *>   cite.py: OK  §2014:8.4.1.2.2 SR5
      *> The refusal is COBOL2270 at each edition that has the phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6993N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-F ASSIGN USING F-NAME
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD OUT-F.
       01 OUT-R PIC X(6).
       WORKING-STORAGE SECTION.
       01 NAMES.
          05 F-NAME PIC X(11) OCCURS 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: pb994-sort-giving-random-access
      *> rules: [SR-12.4.5.5.2-1]
      *> portable: unverified
      *>---
      *> kb/Work PB994 - AN INDEXED FILE DESCRIBED WITH ACCESS MODE RANDOM IS REFUSED AS A SORT GIVING FILE.
      *>   cite.py --check 12.4.5.5.2 "The RANDOM clause shall not be specified for file-names specified in the USING or
      *>     GIVING phrase of a SORT or MERGE statement" -> OK §2023:12.4.5.5.2 SR1
      *> §2023:14.9.40.3 SR12 speaks of USING only; §2023:12.4.5.5.2 SR1 covers GIVING as well.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB994E.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB994E.tmp".
           SELECT F1 ASSIGN TO "PB994E1.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IK.
           SELECT F2 ASSIGN TO "PB994E2.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS RANDOM
               RECORD KEY IS IK2.
           SELECT R1 ASSIGN TO "PB994E3.dat"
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
           SORT SW ASCENDING KEY SK USING F1 GIVING F2
           STOP RUN.
      *>--- test
      *> id: pb994-merge-using-random-access
      *> rules: [SR-12.4.5.5.2-1, SR-14.9.24.3-13]
      *> portable: unverified
      *>---
      *> kb/Work PB994 - AN INDEXED FILE DESCRIBED WITH ACCESS MODE RANDOM IS REFUSED AS A MERGE USING FILE.
      *>   cite.py --check 14.9.24.3 "If file-name-2 or file-name-3 references a relative or an indexed file, its access
      *>     mode shall be sequential or dynamic." -> OK §2023:14.9.24.3 SR13
      *>   cite.py --check 12.4.5.5.2 "The RANDOM clause shall not be specified for file-names specified in the USING or
      *>     GIVING phrase of a SORT or MERGE statement" -> OK §2023:12.4.5.5.2 SR1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB994F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB994F.tmp".
           SELECT F1 ASSIGN TO "PB994F1.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IK.
           SELECT F2 ASSIGN TO "PB994F2.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS RANDOM
               RECORD KEY IS IK2.
           SELECT R1 ASSIGN TO "PB994F3.dat"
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
           MERGE SW ASCENDING KEY SK USING F1 F2 GIVING R1
           STOP RUN.
      *>--- test
      *> id: pb994-sort-using-random-access
      *> rules: [SR-12.4.5.5.2-1, SR-14.9.40.3-12]
      *> portable: unverified
      *>---
      *> kb/Work PB994 - A RELATIVE FILE DESCRIBED WITH ACCESS MODE RANDOM IS REFUSED AS A SORT USING FILE.
      *>   cite.py --check 12.4.5.5.2 "The RANDOM clause shall not be specified for file-names specified in the USING or
      *>     GIVING phrase of a SORT or MERGE statement" -> OK §2023:12.4.5.5.2 SR1
      *>   cite.py --check 14.9.40.3 "If file-name-2 references a relative or an indexed file, its access mode shall be
      *>     sequential or dynamic." -> OK §2023:14.9.40.3 SR12
      *> The refusal names the rule; it used to say the keyed organizations were "the G5 slice".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB994D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB994D.tmp".
           SELECT F1 ASSIGN TO "PB994D1.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IK.
           SELECT F2 ASSIGN TO "PB994D2.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IK2.
           SELECT R1 ASSIGN TO "PB994D3.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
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
           SORT SW ASCENDING KEY SK USING R1 GIVING F1
           STOP RUN.
      *>--- test
      *> id: pb692-access-dynamic-organization-omitted
      *> rules: [SR-12.4.5.5.2-2]
      *> portable: unverified
      *>---
      *> ISO 1989:2023 12.4.5.5.2 syntax rule 2 with the ORGANIZATION clause OMITTED -- the shape a
      *> screen keyed on a written clause would miss. 12.4.5.10.3 general rule 6: "When the
      *> ORGANIZATION clause is not specified, sequential organization with the RECORD SEQUENTIAL
      *> phrase is implied", so F IS a sequential file and DYNAMIC is closed out of it even though
      *> nothing in the entry says SEQUENTIAL. COBOL1858 at every edition (kb/Work PB692).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB692N3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb692n3.dat"
               ACCESS MODE IS DYNAMIC.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(6).
       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT F.
           CLOSE F.
           STOP RUN.
      *>--- test
      *> id: pb692-access-dynamic-organization-sequential
      *> rules: [SR-12.4.5.5.2-2]
      *> portable: unverified
      *>---
      *> ISO 1989:2023 12.4.5.5.2 syntax rule 2 names TWO phrases -- "The DYNAMIC and RANDOM phrases
      *> shall not be specified for a sequential file." This is the DYNAMIC half on the same
      *> explicit ORGANIZATION IS SEQUENTIAL entry: one rule, two spellings, and a screen that
      *> caught only the phrase its repro happened to write would be the two-arm dispatch again.
      *> COBOL1858 at every edition (kb/Work PB692).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB692N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb692n2.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS DYNAMIC.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(6).
       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT F.
           CLOSE F.
           STOP RUN.
      *>--- test
      *> id: pb692-access-random-organization-sequential
      *> rules: [SR-12.4.5.5.2-2]
      *> portable: unverified
      *>---
      *> ISO 1989:2023 12.4.5.5.2 syntax rule 2: "The DYNAMIC and RANDOM phrases shall not be
      *> specified for a sequential file." F's ORGANIZATION clause says SEQUENTIAL, so the RANDOM
      *> phrase is closed out of this entry at every edition -- the general format says the same
      *> structurally (Format 3, the sequential file control entry, admits only
      *> [ ACCESS MODE IS SEQUENTIAL ]). No VERSION_CHANGE_REFERENCE row touches 12.4.5.5, and the
      *> 1985 sequential I-O file control entry likewise offered no ACCESS MODE but SEQUENTIAL, so
      *> all four editions reject. COBOL1858 (kb/Work PB692).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB692N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb692n1.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS RANDOM.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(6).
       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT F.
           CLOSE F.
           STOP RUN.
      *>--- test
      *> id: pb692_line_sequential_access_sequential
      *> rules: [SR-12.4.5.5.2-2]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO 12.4.5.5.2 SR2 bans DYNAMIC and RANDOM for a sequential
      *> file -- and NOTHING ELSE. This is the COMPLEMENT of that
      *> screen: the one legal (organization x access mode) cell the
      *> corpus did not already contain. A static scan of all 1483
      *> SELECT entries in tests/ found LINE SEQUENTIAL paired with an
      *> EXPLICIT "ACCESS MODE IS SEQUENTIAL" exactly ZERO times, so
      *> the LineSequential arm of the screen's organization predicate
      *> had no positive witness at all; a screen is evidence about
      *> what it rejected, never about what it let through.
      *> Rules and derivation of every expected line:
      *>  - 12.4.5.10.3 GR2 puts LINE SEQUENTIAL in the ORGANIZATION
      *>    clause and 12.4.5.2 SR11 makes the entry carrying it one
      *>    "for a sequential file"; 12.4.5.5.2 SR2 bans only DYNAMIC
      *>    and RANDOM there, so ACCESS MODE IS SEQUENTIAL is legal
      *>    and the program COMPILES.
      *>  - 12.4.5.5.3 GR2 a): under sequential access the records of
      *>    a sequential file come back in the order the WRITEs
      *>    established. Two records are written, so they read back
      *>    ALPHA then BRAVO.
      *>  - 9.1.13.2 item 1: an input-output statement "successfully
      *>    executed and no further information is available" is I-O
      *>    status '00' -- OUT/CLS/IN/CLS2 are all 00.
      *>  - 14.9.30.4 GR21: with no next logical record the at end
      *>    condition exists, and 9.1.13.4 item 1 gives that '10', so
      *>    the third READ takes its AT END branch and prints EOF=10.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB692P1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FL ASSIGN TO "pb692p1.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST-L.
       DATA DIVISION.
       FILE SECTION.
       FD FL.
       01 L-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 ST-L PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT FL
           DISPLAY "OUT=" ST-L
           MOVE "ALPHA" TO L-REC
           WRITE L-REC
           MOVE "BRAVO" TO L-REC
           WRITE L-REC
           CLOSE FL
           DISPLAY "CLS=" ST-L
           OPEN INPUT FL
           DISPLAY "IN=" ST-L
           READ FL
               AT END DISPLAY "EOF=" ST-L
           END-READ
           DISPLAY "R1=" L-REC
           READ FL
               AT END DISPLAY "EOF=" ST-L
           END-READ
           DISPLAY "R2=" L-REC
           READ FL
               AT END DISPLAY "EOF=" ST-L
           END-READ
           CLOSE FL
           DISPLAY "CLS2=" ST-L
           GOBACK.
       END PROGRAM PB692P1.
      *>--- test
      *> id: pb2500_assign_constant_name
      *> rules: [SR-13.10.3-2, GR-13.10.4-1, SR-12.4.5.2-4, SR-12.4.5.2-5, SR-8.3.2.1-4, DOC-A.1-71]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB2500 - a word that is BOTH a declared constant-name and
      *> an implementor system-name, written where the ASSIGN clause admits
      *> either ({device-name-1 | literal-1}), names the CONSTANT'S file.
      *>   cite.py --check 13.10.3 "constant-name-1 may be used anywhere
      *>     that a format specifies a literal" -> OK 13.10.3 2)
      *>   cite.py --check 13.10.4 "as if literal-1" -> OK 13.10.4 1)
      *>   cite.py --check 8.3.2.1 "A given word may be used as a
      *>     system-name and as a user-defined word" -> OK 8.3.2.1 4)
      *>   cite.py --check 12.4.5.2 "The meaning and rules for the
      *>     allowable specification of device-name-1 and the value of
      *>     literal-1 are defined by the implementor" -> OK 12.4.5.2 5)
      *> The standard does not say which reading a word that is both gets;
      *> the implementor's determination (docs/CONFORMANCE.md section 7,
      *> DOC-A.1-71; CLAUDE.md rule 1: ISO leaves it open, GnuCOBOL
      *> substitutes the constant) is that the program's own declaration
      *> of the word wins, as it does for the LOCALE clause and the
      *> ALPHABET code-name. Before, PB2500KN mapped to the file
      *> pb2500kn.txt (its device-name-1 spelling) and the constant was
      *> never consulted. A word that names no constant is still
      *> device-name-1 (PB2500DV below).
      *> Each leg can fail: WR and RR are the SAME file only if the
      *> constant was substituted (RR names it by literal); SP is the file
      *> the old reading would have written, so it is absent (an
      *> OPTIONAL file that is not present answers status 05 on OPEN
      *> INPUT, 9.1.13.2 4) / 14.9.27.4 13)); CL shows a device class
      *> followed by a constant; the absent files below are the
      *> abnormal paths, each answering the status the rule gives:
      *>   MS - OPEN INPUT on a file that is not described as optional and
      *>     is not present: status 35 (9.1.13.6 5)), checked through its
      *>     FILE STATUS item.
      *>   DC - the same OPEN with NO FILE STATUS item and a USE AFTER
      *>     STANDARD ERROR declarative (14.6.13.1.3 3): the fatal
      *>     EC-I-O condition applies the I-O status rules, and the
      *>     declarative handles it, so the run continues.
      *>     The third arm, NEITHER a FILE STATUS item NOR a USE
      *>     declarative, ends the run unit (14.6.13.1.3 3) and 8):
      *>     checking is not enabled, so the implementor defines the
      *>     outcome, Annex A.1 item 103), which a golden cannot show because the harness
      *>     requires exit 0: AssignConstantNameTests (kb/Work PB3438).
      *>   DV - a word naming NO constant is device-name-1, the file
      *>     pb2500dv.txt, which is absent: status 35.
      *>   RR - a sequential READ past the last record: AT END, status
      *>     10 (9.1.13.4 1)).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2500AC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WR ASSIGN TO PB2500KN
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-WR.
           SELECT RR ASSIGN TO "pb2500a.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-RR.
           SELECT OPTIONAL SP ASSIGN TO "pb2500kn.txt"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-SP.
           SELECT CL ASSIGN TO DISK KC
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-CL.
           SELECT CR ASSIGN TO "pb2500b.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-CR.
           SELECT MS ASSIGN TO KM
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-MS.
           SELECT DC ASSIGN TO KD
               ORGANIZATION IS SEQUENTIAL.
           SELECT DV ASSIGN TO PB2500DV
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-DV.
       DATA DIVISION.
       FILE SECTION.
       FD  WR.
       01  WR-REC PIC X(5).
       FD  RR.
       01  RR-REC PIC X(5).
       FD  SP.
       01  SP-REC PIC X(5).
       FD  CL.
       01  CL-REC PIC X(5).
       FD  CR.
       01  CR-REC PIC X(5).
       FD  MS.
       01  MS-REC PIC X(5).
       FD  DC.
       01  DC-REC PIC X(5).
       FD  DV.
       01  DV-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  PB2500KN CONSTANT AS "pb2500a.dat".
       01  KC       CONSTANT AS "pb2500b.dat".
       01  KM       CONSTANT AS "pb2500m.dat".
       01  KD       CONSTANT AS "pb2500d.dat".
       01  ST-WR PIC XX VALUE "??".
       01  ST-RR PIC XX VALUE "??".
       01  ST-SP PIC XX VALUE "??".
       01  ST-CL PIC XX VALUE "??".
       01  ST-CR PIC XX VALUE "??".
       01  ST-MS PIC XX VALUE "??".
       01  ST-DV PIC XX VALUE "??".
       PROCEDURE DIVISION.
       DECLARATIVES.
       DC-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON DC.
       DC-ERR-P.
           DISPLAY "USE-DC".
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-P.
           OPEN OUTPUT WR.
           DISPLAY "WR-OPEN=" ST-WR.
           MOVE "ALPHA" TO WR-REC.
           WRITE WR-REC.
           MOVE "BETA " TO WR-REC.
           WRITE WR-REC.
           CLOSE WR.
           OPEN INPUT RR.
           DISPLAY "RR-OPEN=" ST-RR.
           READ RR.
           DISPLAY "RR-1=" RR-REC " " ST-RR.
           READ RR.
           DISPLAY "RR-2=" RR-REC " " ST-RR.
           READ RR
               AT END DISPLAY "RR-AT-END " ST-RR
               NOT AT END DISPLAY "RR-3 UNEXPECTED"
           END-READ.
           CLOSE RR.
           OPEN INPUT SP.
           DISPLAY "SP-OPEN=" ST-SP.
           CLOSE SP.
           OPEN OUTPUT CL.
           MOVE "DISKC" TO CL-REC.
           WRITE CL-REC.
           CLOSE CL.
           OPEN INPUT CR.
           READ CR.
           DISPLAY "CR=" CR-REC " " ST-CR.
           CLOSE CR.
           OPEN INPUT MS.
           DISPLAY "MS-OPEN=" ST-MS.
           OPEN INPUT DC.
           DISPLAY "DC-OPEN-RETURNED".
           OPEN INPUT DV.
           DISPLAY "DV-OPEN=" ST-DV.
           GOBACK.
       END PROGRAM PB2500AC.
