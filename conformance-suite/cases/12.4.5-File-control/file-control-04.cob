      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb2500-assign-constant-numeric
      *> rules: [SR-12.4.5.2-4, SR-13.10.3-2, GR-13.10.4-1]
      *> portable: unverified
      *>---
      *> kb/Work PB2500 - ISO 12.4.5.2 SR4: "Literal-1 shall be an
      *>   alphanumeric literal and shall be neither a figurative
      *>   constant nor a zero-length literal." A constant-name written
      *> as the ASSIGN operand is literal-1 as if written (13.10.4 GR1),
      *> so a constant that stands for a NUMERIC literal violates SR4:
      *> COBOL2645, naming the constant. (The word is no longer read
      *> as device-name-1 once the program declares it a constant.)
      *>   cite.py --check 12.4.5.2 "Literal-1 shall be an alphanumeric
      *>     literal and shall be neither a figurative constant nor a
      *>     zero-length literal" -> OK 12.4.5.2 4)
      *>   cite.py --check 13.10.4 "as if literal-1" -> OK 13.10.4 1)
      *> The 2002, 2014 and 2023 editions refuse it; at 85 the constant
      *> entry itself is refused first (pb2500-assign-constant-below-2002).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2500NUM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WR ASSIGN TO PB2500KN
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  WR.
       01  WR-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  PB2500KN CONSTANT AS 5.
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: pb6074_assign_to_null_first_of_two_operands
      *> rules: [SR-12.4.5.2-5]
      *> portable: unverified
      *>---
      *> kb/Work PB6074 item 10 (PB5802): the two-operand ASSIGN TO message names what the first operand IS. NULL is
      *>   parsed as the predefined NULL at every edition; below COBOL-2002 it is a free word, implementor-name-1
      *>   (§1985:VII.2.3.3 SR3, cite.py: OK; kb/Work PB5802), and from 2002 the reserved predefined address, never a
      *>   literal. The list "NULL "p6074.dat"" is refused at every edition because the implementor allows only a
      *>   device class before the file's name (§2023:12.4.5.2 SR5, which leaves device-name-1 and literal-1 to the
      *>   implementor; docs/conformance/7/DOC-A.1-71.md), and the refusal says "here 'NULL' is not a device class",
      *>   which is what the diagnostics file expects. The text used to call the first operand "a literal".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6074N.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO NULL "p6074.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(10).
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
      *>--- test
      *> id: pb829_assign_device_class
      *> rules: [SR-12.4.5.2-5, FMT-12.4.5.1, DOC-A.1-71, 1985-FMT-VII.2.4.2, 1985-SR-VIII.2.3.3-3, 1985-GR-VIII.2.3.4-5, 1985-SR-IX.2.3.3-3, 1985-GR-IX.2.3.4-6, 1985-FMT-IX.2.4.2, 1985-SR-XIII.2.3.3-3]
      *> accept: [85]
      *>---
      *> kb/Work PB829 (finisher) - ISO 12.4.5.1 prints the ASSIGN clause's TO phrase as a LIST,
      *>   ASSIGN [TO] {device-name-1 | literal-1} ...
      *> with the ellipsis on the inner brace pair, and ISO 12.4.5.2 SR5 leaves "the meaning and rules
      *> for the allowable specification of device-name-1 and the value of literal-1" to the implementor.
      *> WiseOwl COBOL's determination (docs/CONFORMANCE.md section 7, DOC-A.1-71, following GnuCOBOL): ONE
      *> operand names the file, or a device class (DISK or PRINTER) is followed by ONE operand naming
      *> the file.  The second operand was a COBOL0308 parse error before.
      *> The witness: F1 (DISK + literal) and F3 (the literal alone) are the SAME physical file, and so
      *> are F2 (PRINTER + word) and F4 (the word alone) - the device class selects nothing further.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB829AS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO DISK "pb829as1.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN PRINTER PB829AS2
               ORGANIZATION IS SEQUENTIAL.
           SELECT F3 ASSIGN TO "pb829as1.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F4 ASSIGN TO PB829AS2
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(8).
       FD  F2.
       01  R2 PIC X(8).
       FD  F3.
       01  R3 PIC X(8).
       FD  F4.
       01  R4 PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1 F2.
           MOVE "DISKREC1" TO R1.
           WRITE R1.
           MOVE "PRINTREC" TO R2.
           WRITE R2.
           CLOSE F1 F2.
           OPEN INPUT F3 F4.
           READ F3 AT END MOVE "EOF" TO R3.
           READ F4 AT END MOVE "EOF" TO R4.
           DISPLAY "F3=[" R3 "] F4=[" R4 "]".
           CLOSE F3 F4.
           EXIT PROGRAM.
       END PROGRAM PB829AS.
      *>--- test
      *> id: pb5871-assign-using-alphabetic-refused
      *> rules: [SR-12.4.5.2-7]
      *> portable: unverified
      *>---
      *> kb/Work PB5871 - §2023:12.4.5.2 SR7: "Data-name-1 shall
      *>   reference an alphanumeric data item and shall not be
      *>   subordinate to the file description entry for file-name-1."
      *>   WS-ALPHA is PIC A, category alphabetic, a category of its
      *>   own (§2023:8.5.2.1 Table 2), and from COBOL-2014 on no
      *>   sentence treats an alphabetic item as alphanumeric
      *>   (§2014:E.2). Expected: COBOL1810 at 2014 and 2023; the 2002
      *>   twin pb5871-assign-using-alphabetic-2002 accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5871R.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F4 ASSIGN USING WS-ALPHA.
       DATA DIVISION.
       FILE SECTION.
       FD  F4.
       01  R4          PIC X(8).
       WORKING-STORAGE SECTION.
       01  WS-ALPHA    PIC A(11) VALUE "PB5871RSGNA".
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
           STOP RUN.
      *>--- test
      *> id: pb6993_assign_using_subscript_not_literal
      *> rules: [SR-12.4.5.2-7]
      *> portable: unverified
      *>---
      *> kb/Work PB6993 - the ASSIGN USING subscript is a data-name, not
      *> an integer literal: WiseOwl COBOL requires each subscript of a
      *> data-name-n clause operand to be an integer literal
      *> (docs/conformance, D-CLAUSE-SUBSCRIPT), COBOL7354.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6993N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-F ASSIGN USING F-NAME (I)
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD OUT-F.
       01 OUT-R PIC X(6).
       WORKING-STORAGE SECTION.
       01 I PIC 9 VALUE 2.
       01 NAMES.
          05 F-NAME PIC X(11) OCCURS 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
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
