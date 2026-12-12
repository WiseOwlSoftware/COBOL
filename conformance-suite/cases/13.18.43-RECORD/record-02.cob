      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb721-record-varying-inverted-range
      *> rules: [SR-13.18.43.3-5]
      *> portable: unverified
      *>---
      *> ISO 13.18.43.3 SR5: "Integer-3 shall be greater than integer-2." The clause
      *> states FROM 20 TO 5.
      *> !! THE RULE IS ABOUT THE CLAUSE, AND THE COMPILER MUST SAY SO. Before kb/Work
      *> PB721 this compiled clean at every edition and the program learned about it only
      *> at run time, as an I-O status '44' on the first WRITE - which is 13.18.43.4
      *> GR14 a)'s CONSEQUENCE ("If the number of bytes in the record to be written is
      *> less than integer-2 or greater than integer-3 ... the EC-I-O-LOGIC-ERROR
      *> exception condition is set to exist"), never the clause's diagnosis. An inverted
      *> range makes EVERY write unsuccessful, so the run-time report is also unusably
      *> late.
      *> A record description cannot satisfy an inverted range either (no size is both at
      *> least 20 and at most 5), so the SR4 diagnostic accompanies this one by necessity;
      *> the .err names SR5's own sentence, which is the fact under test. kb/Work PB721.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB721SR5.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb721sr5.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD IS VARYING IN SIZE FROM 20 TO 5 DEPENDING ON WS-LEN.
       01 F-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01 WS-LEN PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT F
           CLOSE F
           STOP RUN.
      *>--- test
      *> id: pb5801_record_depending_level66
      *> rules: [SR-13.18.43.3-6]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5801. §2023:13.18.43.3 SR6: "Data-name-1 shall describe
      *>   an elementary unsigned integer in the working-storage" (or
      *>   local-storage or linkage) section. LN66 RENAMES the PIC 99 item
      *>   G-LN, whose attributes it has (§2023:13.18.45.4 GR1): legal.
      *> DERIVATION. §2023:13.18.43.4 GR11: "the number of bytes in the
      *>   record shall be placed into the data item referenced by
      *>   data-name-1 before any RELEASE, REWRITE, or WRITE statement", so
      *>   the records written are ABC (3) and VWXYZ (5). GR15: after a
      *>   READ "the contents of the data item referenced by data-name-1
      *>   will indicate the number" of bytes in the record just read:
      *>   G-LN is set to 03, then 05.
      *> Fails if the compiler ends with an exception (it did, kb/Work
      *>   PB5801), or a record length is taken from or stored into
      *>   anywhere but G-LN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5801R2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO P5801R2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           RECORD IS VARYING IN SIZE FROM 1 TO 10 CHARACTERS
               DEPENDING ON LN66.
       01  R1 PIC X(10).
       WORKING-STORAGE SECTION.
       01  G1.
           02  G-LN PIC 99.
       66  LN66 RENAMES G-LN.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F1.
           MOVE "ABCDEFGHIJ" TO R1.
           MOVE 3 TO LN66.
           WRITE R1.
           MOVE "VWXYZ" TO R1.
           MOVE 5 TO G-LN.
           WRITE R1.
           CLOSE F1.
           OPEN INPUT F1.
           MOVE 0 TO G-LN.
           READ F1 AT END DISPLAY "EOF".
           DISPLAY "LEN " G-LN " " R1 (1:LN66).
           MOVE 0 TO G-LN.
           READ F1 AT END DISPLAY "EOF".
           DISPLAY "LEN " G-LN " " R1 (1:LN66).
           CLOSE F1.
           GOBACK.
       END PROGRAM PB5801R2.
      *>--- test
      *> id: pb6993_record_depending_subscripted_85
      *> rules: [SR-13.18.43.3-6]
      *> portable: unverified
      *>---
      *> kb/Work PB6993 - at COBOL-85 the RECORD clause's DEPENDING ON
      *> data-name-1 takes no subscript: a data-name in a general format
      *> "represents a word which must not be reference-modified,
      *> subscripted, or qualified unless specifically permitted by the
      *> rules of the format".
      *>   cite.py: OK  §1985:III.2 p69
      *> COBOL-2002 admits it (pb6993_record_depending_subscripted); the
      *> refusal at 85 is COBOL2024.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6993N3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT V-F ASSIGN TO "P6993N3.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD V-F RECORD IS VARYING IN SIZE FROM 1 TO 9
              DEPENDING ON R-LEN (2).
       01 V-R PIC X(9).
       WORKING-STORAGE SECTION.
       01 LENS.
          05 R-LEN PIC 9(2) OCCURS 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: pb5810_record_depending_elementary_relative
      *> rules: [SR-13.18.43.3-6, FMT-13.18.43.2, FMT-13.4.6.2, SR-13.4.5.3-5, SR-13.4.5.3-7]
      *> accept: [85, 2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5810 - the accepted sibling of pb5810-record-depending-table-element-relative: the same relative file with an
      *> ELEMENTARY unsigned integer DEPENDING item, the one §2023:13.18.43.3 SR6 admits. The length register is used:
      *> §2023:13.18.43.4 GR14 makes a WRITE of a record outside FROM 2 TO 8 unsuccessful, I-O status 44 (§2023:9.1.13.7 GR4a,
      *> and a length inside the range writes (status 00). Expected: "W9 44" for 9, "W5 00" for 5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5810OK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RL ASSIGN TO "pb5810ok.rel"
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD RL RECORD IS VARYING IN SIZE FROM 2 TO 8 CHARACTERS
           DEPENDING ON TL.
       01 RL-R PIC X(8).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 TL PIC 99.
       PROCEDURE DIVISION.
       P.
           OPEN OUTPUT RL
           MOVE "12345678" TO RL-R
           MOVE 9 TO TL
           WRITE RL-R INVALID KEY DISPLAY "IK" END-WRITE
           DISPLAY "W9 " FS
           MOVE 5 TO TL
           WRITE RL-R INVALID KEY DISPLAY "IK" END-WRITE
           DISPLAY "W5 " FS
           CLOSE RL
           EXIT PROGRAM.
       END PROGRAM PB5810OK.
      *>--- test
      *> id: pb6993_record_depending_subscripted
      *> rules: [SR-13.18.43.3-6, GR-13.18.43.4-13, GR-13.18.43.4-15, SR-8.4.2.3.3-5]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB6984, PB6993 - the RECORD clause's DEPENDING ON
      *> data-name-1 takes a subscript from COBOL-2002 on. A data-name-n
      *> operand is "User-defined word, including qualification and
      *> subscripting if needed".
      *>   cite.py: OK  §2023:5.2.4
      *> The clause's one rule on the operand refuses no subscript:
      *> "Data-name-1 shall describe an elementary unsigned integer in
      *> the working-storage, local-storage, or linkage section."
      *>   cite.py: OK  §2023:13.18.43.3 SR6
      *>   cite.py: OK  §2014:13.18.43.2 SR5
      *>   cite.py: OK  §2002:13.16.41.2 SR5
      *> A table element reference shall be subscripted.
      *>   cite.py: OK  §2023:8.4.2.3.3 SR5
      *> The subscripts are integer literals (docs/conformance,
      *> D-CLAUSE-SUBSCRIPT).
      *>
      *> GR13a: the number of bytes a WRITE sends is given "by the
      *> content of the data item referenced by data-name-1".
      *>   cite.py: OK  §2023:13.18.43.4 GR13a
      *> GR15: after a READ "the contents of the data item referenced by
      *> data-name-1 will indicate the number of bytes in the record just
      *> read".
      *>   cite.py: OK  §2023:13.18.43.4 GR15
      *>
      *> Derived: R-LEN (2) is 3 and R-LEN (1) is 9 at the WRITE, so the
      *> record holds the 3 bytes "ABC". R-LEN (2) is zeroed before the
      *> READ, which sets it to 3 again; R-LEN (1) keeps 9. A length
      *> taken from R-LEN (1) would write 9 bytes and read back 09.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6993RD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT V-F ASSIGN TO "P6993RD.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD V-F RECORD IS VARYING IN SIZE FROM 1 TO 9
              DEPENDING ON R-LEN (2).
       01 V-R PIC X(9).
       WORKING-STORAGE SECTION.
       01 LENS.
          05 R-LEN PIC 9(2) OCCURS 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 9 TO R-LEN (1)
           MOVE 3 TO R-LEN (2)
           OPEN OUTPUT V-F
           MOVE "ABCDEFGHI" TO V-R
           WRITE V-R
           CLOSE V-F
           MOVE 0 TO R-LEN (2)
           OPEN INPUT V-F
           READ V-F
               AT END DISPLAY "NO RECORD"
           END-READ
           DISPLAY R-LEN (2) " " R-LEN (1) " " V-R (1:R-LEN (2))
           CLOSE V-F
           GOBACK.
       END PROGRAM PB6993RD.
      *>--- test
      *> id: l1c23_record_varying_bounds_depending
      *> rules: [SR-13.18.43.3-6, GR-13.18.43.4-7, GR-13.18.43.4-12]
      *> accept: [85, 2002]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.43.4 7) and 12) — VARYING min/max bounds; DEPENDING item untouched by I-O verbs
      *> GR7: "Format 2 is used to specify variable-length records. Integer-2 specifies the minimum
      *>   number of bytes to be contained in any record of the file. Integer-3 specifies the maximum
      *>   number of bytes in any record of the file."
      *>   cite.py: OK  §2023:13.18.43.4 GR7  (General rules)
      *> GR12: "If data-name-1 is specified, the execution of a DELETE, RELEASE, REWRITE, START, or
      *>   WRITE statement or the unsuccessful execution of a READ or RETURN statement does not alter
      *>   the content of the data item referenced by data-name-1."
      *>   cite.py: OK  §2023:13.18.43.4 GR12  (General rules)
      *> Supporting rules:
      *>   GR13 a) the size written is "the content of the data item referenced by data-name-1"
      *>     cite.py: OK  §2023:13.18.43.4 GR13  (General rules)
      *>   GR14 a) out-of-range size: "If a REWRITE or WRITE statement is being executed, the
      *>     EC-I-O-LOGIC-ERROR exception condition is set to exist, and the execution of the REWRITE or
      *>     WRITE statement is unsuccessful."  cite.py: OK  §2023:13.18.43.4 GR14  (General rules)
      *>   §2023:9.1.13.7 GR4a I-O status 44: "an attempt is made to write or rewrite a record that is
      *>     larger than the largest or smaller than the smallest record allowed by the RECORD IS VARYING
      *>     clause"   cite.py: OK  §2023:9.1.13.7 GR4a  (Logic error condition with unsuccessful completion)
      *>   GR15 "after the successful execution of a READ or RETURN statement for the file, the contents
      *>     of the data item referenced by data-name-1 will indicate the number of bytes in the record
      *>     just read"   cite.py: OK  §2023:13.18.43.4 GR15  (General rules)
      *> Every file is VARYING IN SIZE FROM 5 TO 20.  Checking is off, so an EC only fails the statement.
      *> EXPECTED OUTPUT, derived (GR7 = the 44/00 outcomes at the bounds; GR12 = the L= value printed
      *> after each DELETE/RELEASE/REWRITE/START/WRITE and each unsuccessful READ/RETURN):
      *>   W4 44 L= 4       4 < integer-2 (5): unsuccessful, 44; WRITE leaves L (GR12).
      *>   W5 00 L= 5       5 = minimum: written; L unaltered.
      *>   W20 00 L=20      20 = maximum: written; L unaltered.
      *>   W21 44 L=21      21 > integer-3 (20): 44; L unaltered.
      *>   R 00 L= 5 [ABCDE]                first record read back: 5 bytes (GR15 sets L).
      *>   R 00 L=20 [ABCDEFGHIJKLMNOPQRST] second record: 20 bytes.
      *>   E 10 L=99        unsuccessful READ (at end, status 10) leaves the 99 moved beforehand.
      *>   S 00 L=77        indexed START: L (77) unaltered.
      *>   RF 23 L=66       unsuccessful keyed READ (no record ZZZ, 23): L unaltered.
      *>   RK 00 L= 5       successful keyed READ of AAA (written with L=5): GR15 L= 5.
      *>   RW 00 L=15       REWRITE at 15 bytes (within 5..20): succeeds; L unaltered.
      *>   RW 44 L=25       REWRITE at 25 > 20: 44; L unaltered.
      *>   D 00 L=55        DELETE of BBB: L unaltered.
      *>   RK 00 L=15       AAA read back: the successful REWRITE made it 15 bytes.
      *>   RL  5            RELEASE with LS = 5: LS unaltered.
      *>   RL  7            RELEASE with LS = 7: LS unaltered.
      *>   RT  7 AAA        RETURN in key order: AAA first, released at 7 bytes (GR15).
      *>   RT  5 BBB        then BBB at 5 bytes.
      *>   RE 88            unsuccessful RETURN (at end) leaves the 88 moved beforehand.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C23O.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "L1C23F1.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS1.
           SELECT F2 ASSIGN TO "L1C23F2.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K2
               FILE STATUS IS FS2.
           SELECT S1 ASSIGN TO "L1C23S1.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           RECORD IS VARYING IN SIZE FROM 5 TO 20 CHARACTERS
               DEPENDING ON L1.
       01  R1 PIC X(20).
       FD  F2
           RECORD IS VARYING IN SIZE FROM 5 TO 20 CHARACTERS
               DEPENDING ON L2.
       01  R2.
           05  K2 PIC X(3).
           05  D2 PIC X(17).
       SD  S1
           RECORD IS VARYING IN SIZE FROM 5 TO 20 CHARACTERS
               DEPENDING ON LS.
       01  SR.
           05  SK PIC X(3).
           05  SD1 PIC X(17).
       WORKING-STORAGE SECTION.
       01  FS1 PIC XX.
       01  FS2 PIC XX.
       01  L1 PIC 99.
       01  L2 PIC 99.
       01  LS PIC 99.
       01  EOF-S PIC X VALUE "N".
       01  L1-E PIC Z9.
       01  L2-E PIC Z9.
       01  LS-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F1
           MOVE "ABCDEFGHIJKLMNOPQRST" TO R1
           MOVE 4 TO L1
           WRITE R1
           MOVE L1 TO L1-E
           DISPLAY "W4 " FS1 " L=" L1-E
           MOVE 5 TO L1
           WRITE R1
           MOVE L1 TO L1-E
           DISPLAY "W5 " FS1 " L=" L1-E
           MOVE 20 TO L1
           WRITE R1
           MOVE L1 TO L1-E
           DISPLAY "W20 " FS1 " L=" L1-E
           MOVE 21 TO L1
           WRITE R1
           MOVE L1 TO L1-E
           DISPLAY "W21 " FS1 " L=" L1-E
           CLOSE F1
           OPEN INPUT F1
           READ F1 AT END CONTINUE END-READ
           MOVE L1 TO L1-E
           DISPLAY "R " FS1 " L=" L1-E " [" R1 (1:L1) "]"
           READ F1 AT END CONTINUE END-READ
           MOVE L1 TO L1-E
           DISPLAY "R " FS1 " L=" L1-E " [" R1 (1:L1) "]"
           MOVE 99 TO L1
           READ F1 AT END
               CONTINUE
           END-READ
           MOVE L1 TO L1-E
           DISPLAY "E " FS1 " L=" L1-E
           CLOSE F1.
       M2.
           OPEN OUTPUT F2
           MOVE "AAAAAAAAAAAAAAAAAAAA" TO R2
           MOVE 5 TO L2
           WRITE R2 INVALID KEY CONTINUE END-WRITE
           MOVE "BBBBBBBBBBBBBBBBBBBB" TO R2
           MOVE 12 TO L2
           WRITE R2 INVALID KEY CONTINUE END-WRITE
           CLOSE F2
           OPEN I-O F2
           MOVE "AAA" TO K2
           MOVE 77 TO L2
           START F2 KEY IS EQUAL TO K2 INVALID KEY CONTINUE END-START
           MOVE L2 TO L2-E
           DISPLAY "S " FS2 " L=" L2-E
           MOVE "ZZZ" TO K2
           MOVE 66 TO L2
           READ F2 KEY IS K2 INVALID KEY
               CONTINUE
           END-READ
           MOVE L2 TO L2-E
           DISPLAY "RF " FS2 " L=" L2-E
           MOVE "AAA" TO K2
           READ F2 KEY IS K2 INVALID KEY CONTINUE END-READ
           MOVE L2 TO L2-E
           DISPLAY "RK " FS2 " L=" L2-E
           MOVE 15 TO L2
           REWRITE R2 INVALID KEY CONTINUE END-REWRITE
           MOVE L2 TO L2-E
           DISPLAY "RW " FS2 " L=" L2-E
           MOVE 25 TO L2
           REWRITE R2 INVALID KEY CONTINUE END-REWRITE
           MOVE L2 TO L2-E
           DISPLAY "RW " FS2 " L=" L2-E
           MOVE "BBB" TO K2
           MOVE 55 TO L2
           DELETE F2 INVALID KEY CONTINUE END-DELETE
           MOVE L2 TO L2-E
           DISPLAY "D " FS2 " L=" L2-E
           MOVE "AAA" TO K2
           READ F2 KEY IS K2 INVALID KEY CONTINUE END-READ
           MOVE L2 TO L2-E
           DISPLAY "RK " FS2 " L=" L2-E
           CLOSE F2.
       M3.
           SORT S1 ON ASCENDING KEY SK
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P
           EXIT PROGRAM.
       IN-P SECTION.
       I1.
           MOVE "BBBBBBBBBBBBBBBBBBBB" TO SR
           MOVE 5 TO LS
           RELEASE SR
           MOVE LS TO LS-E
           DISPLAY "RL " LS-E
           MOVE "AAAAAAAAAAAAAAAAAAAA" TO SR
           MOVE 7 TO LS
           RELEASE SR
           MOVE LS TO LS-E
           DISPLAY "RL " LS-E.
       OUT-P SECTION.
       O1.
           RETURN S1 AT END
               MOVE "Y" TO EOF-S
           END-RETURN
           MOVE LS TO LS-E
           DISPLAY "RT " LS-E " " SK
           RETURN S1 AT END
               MOVE "Y" TO EOF-S
           END-RETURN
           MOVE LS TO LS-E
           DISPLAY "RT " LS-E " " SK
           MOVE 88 TO LS
           RETURN S1 AT END
               MOVE "Y" TO EOF-S
           END-RETURN
           MOVE LS TO LS-E
           DISPLAY "RE " LS-E.
       END PROGRAM L1C23O.
      *>--- test
      *> id: pb6993_record_depending_subscript_out_of_range
      *> rules: [SR-13.18.43.3-6, GR-8.4.2.3.4-2]
      *> portable: unverified
      *>---
      *> kb/Work PB6993 - the RECORD clause's DEPENDING ON subscript is
      *> the literal 3 on a table of 2 occurrences. "The highest
      *> permissible occurrence number for any given dimension of a
      *> fixed-capacity or occurs-depending table is the maximum number
      *> of occurrences".
      *>   cite.py: OK  §2023:8.4.2.3.4 GR2
      *> A literal subscript is known at compile time, so the reference
      *> is refused there (docs/conformance, D-CLAUSE-SUBSCRIPT),
      *> COBOL7355; compiled, the length register would lie past the
      *> table.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6993R2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT V-F ASSIGN TO "P6993RN.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD V-F RECORD IS VARYING IN SIZE FROM 1 TO 9
              DEPENDING ON R-LEN (3).
       01 V-R PIC X(9).
       WORKING-STORAGE SECTION.
       01 LENS.
          05 R-LEN PIC 9(2) OCCURS 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: pb6993_record_depending_subscript_non_table
      *> rules: [SR-13.18.43.3-6, SR-8.4.2.3.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB6993 - the RECORD clause's DEPENDING ON operand R-LEN
      *> is subscripted but neither it nor an item it is subordinate to
      *> has an OCCURS clause. "If a subscript is specified, the data
      *> description entry describing qualified-data-name-1 [...] shall
      *> contain an OCCURS clause or shall be subordinate to a data
      *> description entry that contains an OCCURS clause."
      *>   cite.py: OK  §2023:8.4.2.3.3 SR2
      *> COBOL2096.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6993R4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT V-F ASSIGN TO "P6993RN.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD V-F RECORD IS VARYING IN SIZE FROM 1 TO 9
              DEPENDING ON R-LEN (1).
       01 V-R PIC X(9).
       WORKING-STORAGE SECTION.
       01 R-LEN PIC 9(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: pb6993_record_depending_subscript_not_literal
      *> rules: [SR-13.18.43.3-6, SR-8.4.2.3.3-5]
      *> portable: unverified
      *>---
      *> kb/Work PB6993 - the RECORD clause's DEPENDING ON subscript is
      *> the data-name K, not an integer literal: WiseOwl COBOL requires
      *> each subscript of a data-name-n clause operand to be an integer
      *> literal (docs/conformance, D-CLAUSE-SUBSCRIPT), COBOL7354.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6993R3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT V-F ASSIGN TO "P6993RN.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD V-F RECORD IS VARYING IN SIZE FROM 1 TO 9
              DEPENDING ON R-LEN (K).
       01 V-R PIC X(9).
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 2.
       01 LENS.
          05 R-LEN PIC 9(2) OCCURS 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: pb721_zero_length_record_2002
      *> rules: [SR-13.18.43.3-7]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> The COBOL-2002 half of the Annex A.3 item 43 claim (the 2023 witness is
      *> conformance-suite/cases/8.5.4-Zero-length-items/pb721_zero_length_record.cob, which carries the full
      *> derivation). §2002:13.16.41.2 SR6 (cite.py --check OK): "Integer-2 shall be greater than or equal
      *> to zero." is the first text to permit a zero minimum, so RECORD IS VARYING IN SIZE FROM 0 is legal
      *> from 2002 and a zero-length record round-trips on a sequential and a relative file. COBOL-85 has no
      *> such rule (§1985:VII.3.8.3) and §1985:III.2 bars a zero integer, so --std 85 refuses it
      *> (kb/Work PB5196; pb5196-record-varying-zero-minimum-1985). Until PB5196 this program was the
      *> accepted-at-85 twin, on the reading that no edition gate existed; the 1985 text, now in the
      *> repository, says otherwise.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB721-ZERO-LEN-85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ ASSIGN TO "pb721z85-sq.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-ST.
           SELECT RL ASSIGN TO "pb721z85-rl.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS WS-RK
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  SQ RECORD IS VARYING IN SIZE FROM 0 TO 20 CHARACTERS
               DEPENDING ON WS-LEN.
       01  SQ-REC PIC X(20).
       FD  RL RECORD IS VARYING IN SIZE FROM 0 TO 20 CHARACTERS
               DEPENDING ON WS-LEN.
       01  RL-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-ST  PIC XX.
       01  WS-RK  PIC 9(4) VALUE 0.
       01  WS-LEN PIC 9(4) VALUE 0.
       01  WS-Z   PIC X(10) VALUE ALL "-".
       PROCEDURE DIVISION.
       MAIN.
           MOVE ALL "-" TO WS-Z
           MOVE 0 TO WS-LEN
           MOVE SPACES TO SQ-REC
           OPEN OUTPUT SQ
           WRITE SQ-REC
           DISPLAY "SQ W=" WS-ST
           CLOSE SQ
           MOVE 99 TO WS-LEN
           OPEN INPUT SQ
           READ SQ INTO WS-Z
               AT END DISPLAY "SQ ATEND"
           END-READ
           DISPLAY "SQ R=" WS-ST " LEN=" WS-LEN
           DISPLAY "SQ Z=[" WS-Z "]"
           CLOSE SQ

           MOVE ALL "-" TO WS-Z
           MOVE 0 TO WS-LEN
           MOVE SPACES TO RL-REC
           OPEN OUTPUT RL
           WRITE RL-REC INVALID KEY CONTINUE END-WRITE
           DISPLAY "RL W=" WS-ST
           CLOSE RL
           MOVE 99 TO WS-LEN
           OPEN INPUT RL
           READ RL INTO WS-Z
               AT END DISPLAY "RL ATEND"
           END-READ
           DISPLAY "RL R=" WS-ST " LEN=" WS-LEN
           DISPLAY "RL Z=[" WS-Z "]"
           CLOSE RL
           GOBACK.
       END PROGRAM PB721-ZERO-LEN-85.
      *>--- test
      *> id: pb5196_record_contains_zero_minimum_2002
      *> rules: [SR-13.18.43.3-8]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5196 - §2002:13.16.41.2 SR7 (cite.py --check OK): "Integer-4
      *> shall be greater than or equal to zero." (§2023:13.18.43.3 SR8, the same
      *> words.) It is the express override of the nonzero default for an integer
      *> (§2023:5.5 SR1), so RECORD CONTAINS 0 TO 5 CHARACTERS is
      *> legal from 2002. At COBOL-85 no rule of §1985:VII.3.8 allows zero and
      *> §1985:III.2 says an integer "must be neither signed nor zero unless
      *> explicitly allowed by the rules for that format", so it is refused
      *> there (pb5196-record-contains-zero-minimum-1985).
      *> A translate-only test: it ends in STOP RUN with no output.
      *> Fails if: the clause is refused at 2002, 2014 or 2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5196ZM2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb5196zm2.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           RECORD CONTAINS 0 TO 5 CHARACTERS.
       01  R1 PIC X(5).
       PROCEDURE DIVISION.
       P1.
           DISPLAY "OK"
           GOBACK.
       END PROGRAM PB5196ZM2.
      *>--- test
      *> id: pb5196-record-contains-equal-bounds-2002
      *> rules: [SR-13.18.43.3-9]
      *> portable: unverified
      *>---
      *> kb/Work PB5196 - §2002:13.16.41.2 SR8 (cite.py --check OK): "Integer-5
      *> shall be greater than integer-4." (§2023:13.18.43.3 SR9 is the same
      *> words.) The clause states 5 TO 5, so integer-5 is not greater: refused
      *> from 2002. At COBOL-85 the same clause is legal (§1985:VII.3.8 prints
      *> no such rule; golden pb5196_record_contains_equal_bounds).
      *> Fails if: the program compiles at 2002, 2014 or 2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5196EQR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb5196eqr.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           RECORD CONTAINS 5 TO 5 CHARACTERS.
       01  R1 PIC X(5).
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
