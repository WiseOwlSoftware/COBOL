*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb332-start-key-needs-operator
*> rules: [FMT-14.9.41.2]
*> portable: unverified
*>---
      *> ISO 14.9.41.2 prints the KEY phrase as `KEY relational-operator { data-name-1 |
      *> record-key-name-1 }`. relational-operator carries NO brackets - verified on the 600 dpi render
      *> of printed folio 754 - so writing the KEY phrase without an operator is not a spelling of this
      *> format. 14.9.41.4 GR15 supplies the implied comparison only for the OTHER case: "If the KEY
      *> phrase is not specified, the behavior is the same as if KEY IS EQUAL TO data-name-1 or
      *> record-key-name-1 had been specified" - the whole phrase omitted, never the operator alone.
      *> The spelling below compiled and RAN until kb/Work PB332, positioning as though EQUAL had been
      *> written; an under-rejection is the half of a format defect no golden ever notices, because the
      *> program that provokes it is the one nobody writes on purpose.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB332N3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "pb332n3.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY
               FILE STATUS IS ST1.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 IX-KEY PIC X(4).
          05 IX-VAL PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST1 PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT IXF
           MOVE "AA01" TO IX-KEY
           START IXF KEY IS IX-KEY
               INVALID KEY DISPLAY "INVALID"
           END-START
           CLOSE IXF
           STOP RUN.
*>--- test
*> id: pb332-start-length-word-required
*> rules: [FMT-14.9.41.2]
*> portable: unverified
*>---
      *> ISO 14.9.41.2 prints `[ WITH LENGTH arithmetic-expression-1 ]` with LENGTH UNDERLINED.
      *> 5.2.2: an underlined uppercase word is a KEYWORD and is "required in order to select the
      *> functionality associated with that keyword". PB332 made WITH optional because it is NOT
      *> underlined; LENGTH is, so dropping LENGTH is not conforming source. 4.2.2 requires a
      *> mechanism "to indicate violations of the general formats and the explicit syntax rules of
      *> standard COBOL", and strict mode is where this compiler provides it. This file is the
      *> guard on that asymmetry: it writes the optional word and omits the required one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB332N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "pb332n1.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY
               FILE STATUS IS ST1.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 IX-KEY PIC X(4).
          05 IX-VAL PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST1 PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT IXF
           MOVE "AA" TO IX-KEY
           START IXF KEY IS >= IX-KEY WITH 2
               INVALID KEY DISPLAY "INVALID"
           END-START
           CLOSE IXF
           STOP RUN.
*>--- test
*> id: pb332_start_length_optional_with
*> rules: [FMT-14.9.41.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> !! WITH IS AN OPTIONAL WORD OF THE START LENGTH PHRASE (kb/Work PB332).
      *> ISO 14.9.41.2 prints `[ WITH LENGTH arithmetic-expression-1 ]` with LENGTH underlined and
      *> WITH NOT underlined - measured off the PDF's vector rectangles and confirmed on the 600 dpi
      *> render of printed folio 754. 5.2.3: an uppercase word "not underlined in general formats"
      *> is an OPTIONAL word; 8.3.2.4.3: such a word "may be specified at the user's option with no
      *> effect on the semantics of the format". So START ... LENGTH n and START ... WITH LENGTH n
      *> are the SAME statement, and the first was rejected COBOL0001 until PB332.
      *> DERIVATION - every line below follows from the printed rules, nothing from the compiler.
      *>  . The file holds AA01, AA02, BB01 (14.9.51 WRITE, ascending prime keys).
      *>  . 14.9.41.4 GR17 b): the temporary key area is "the length specified in the LENGTH clause,
      *>    if specified" - so LENGTH 2 makes it "AA" out of the moved key AAZZ; c) truncates each
      *>    record's key to the same 2 characters; e) 1. sets the file position indicator to "the
      *>    first logical record whose key satisfies the comparison". "AA" >= "AA" holds for AA01,
      *>    the first record, so both L1 and L2 read AA01.
      *>  . With no LENGTH phrase the temporary area is "the length of data-name-1" (GR17 b)) = 4,
      *>    and "AA01" >= "AAZZ" and "AA02" >= "AAZZ" are false while "BB01" >= "AAZZ" is true, so
      *>    N1 reads BB01. That contrast is what proves LENGTH 2 was actually honoured and not
      *>    silently ignored.
      *>  . 14.9.41.4 GR4 updates the I-O status; 9.1.13.2 rule 1 gives '00' for a successfully
      *>    executed input-output statement, which covers both the START and the READ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB332SWL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "pb332swl.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY
               FILE STATUS IS ST1.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 IX-KEY PIC X(4).
          05 IX-VAL PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST1 PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT IXF
           MOVE "AA01" TO IX-KEY MOVE "ONE " TO IX-VAL WRITE IX-REC
           MOVE "AA02" TO IX-KEY MOVE "TWO " TO IX-VAL WRITE IX-REC
           MOVE "BB01" TO IX-KEY MOVE "THRE" TO IX-VAL WRITE IX-REC
           CLOSE IXF
           OPEN INPUT IXF
      *> L1 - the LENGTH phrase written WITHOUT the optional word WITH.
           MOVE "AAZZ" TO IX-KEY
           START IXF KEY IS >= IX-KEY LENGTH 2
               INVALID KEY DISPLAY "L1=INVALID"
           END-START
           DISPLAY "L1-START=" ST1
           READ IXF NEXT RECORD
               AT END DISPLAY "L1=EOF"
           END-READ
           DISPLAY "L1=" IX-KEY "|" IX-VAL "|" ST1
      *> L2 - the identical statement WITH the optional word written.
           MOVE "AAZZ" TO IX-KEY
           START IXF KEY IS >= IX-KEY WITH LENGTH 2
               INVALID KEY DISPLAY "L2=INVALID"
           END-START
           DISPLAY "L2-START=" ST1
           READ IXF NEXT RECORD
               AT END DISPLAY "L2=EOF"
           END-READ
           DISPLAY "L2=" IX-KEY "|" IX-VAL "|" ST1
      *> N1 - no LENGTH phrase at all: the full 4-character key is compared.
           MOVE "AAZZ" TO IX-KEY
           START IXF KEY IS >= IX-KEY
               INVALID KEY DISPLAY "N1=INVALID"
           END-START
           READ IXF NEXT RECORD
               AT END DISPLAY "N1=EOF"
           END-READ
           DISPLAY "N1=" IX-KEY "|" IX-VAL "|" ST1
           CLOSE IXF
           DISPLAY "DONE"
           GOBACK.
END PROGRAM PB332SWL.
*>--- test
*> id: pb870-start-first-last-relative-85
*> rules: [GR-14.9.41.4-11, GR-14.9.41.4-12]
*> portable: unverified
*>---
      *> kb/Work PB870 - START FIRST and START LAST on a RELATIVE file, the organization whose rules GR11 and
      *> GR12 (ISO 14.9.41.4) were dated 2014 while their INDEXED twins GR18/GR19 and the SEQUENTIAL twins
      *> GR20/GR21 were dated 2002. FIRST and LAST are ONE construct (14.9.41.2 prints one general format),
      *> start-first-last-2002 in tests/version-matrix/constructs.json, so the introduction gate speaks for
      *> every organization: below 2002 each of the two statements below is COBOL0900 ("START FIRST/LAST
      *> requires COBOL-2002"). The positive twin is l1_start_first_last_relative, accepted from 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB870N85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFL ASSIGN TO "pb870n85.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD RFL.
       01 RFL-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT RFL
           START RFL FIRST
               INVALID KEY DISPLAY "FIRST-INVALID"
           END-START
           START RFL LAST
               INVALID KEY DISPLAY "LAST-INVALID"
           END-START
           CLOSE RFL
           STOP RUN.
*>--- test
*> id: pb1099_record_key_source_national
*> rules: [GR-14.9.41.4-13]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1099 review R1-3 - START ... WITH LENGTH on a NATIONAL
      *> record-key-name-1 (the SOURCE phrase's key) counts NATIONAL
      *> CHARACTER POSITIONS, and the positions run across the key's
      *> data-name-2 segments in the order specified.
      *>   cite.py --check 14.9.41.4 "if data-name-1 or record-key-name-1
      *>     is of class national, arithmetic-expression-1 is the number
      *>     of national character positions" -> OK 14.9.41.4 13)
      *>   cite.py --check 12.4.5.12.3 "Record-key-name-1 has the class
      *>     and category of data-name-2" -> OK 12.4.5.12.3 5)
      *>   cite.py --check 12.4.5.12.4 "Record-key-name-1 defines a record
      *>     key consisting of the concatenation of all occurrences of
      *>     data-name-2 in the order specified" -> OK 12.4.5.12.4 2)
      *>   cite.py --check 14.9.41.4 "or else the length of
      *>     record-key-name-1, if specified" -> OK 14.9.41.4 17) b)
      *> IX-RK is IX-B then IX-A, both PIC N(2), so it is a national key
      *> of four positions (eight bytes). The three records' keys are
      *>   REC1 N"BB01"   REC2 N"AB02"   REC3 N"BA03"
      *> and in ascending key order: AB02 (REC2), BA03 (REC3), BB01 (REC1).
      *> EXPECTED OUTPUT, DERIVED FROM THE RULES:
      *>   W1 00 / W2 00 / W3 00   the three keys are distinct.
      *>   L1 00 / L1 00 REC3   IX-B = N"B " (MOVE pads with the national
      *>        space), START KEY IS = IX-RK WITH LENGTH 1: the first key
      *>        whose first POSITION is B is BA03. (A byte count would
      *>        compare one byte, 00, which every key starts with: REC2.)
      *>   L2 00 / L2 00 REC3   IX-B = N"A ", START KEY IS > IX-RK WITH
      *>        LENGTH 1: the first key whose first position exceeds A is
      *>        BA03. (By bytes: nothing exceeds 00 -> '23'.)
      *>   L3 00 / L3 00 REC1   IX-B = N"BB", IX-A = N"0Z", START KEY IS
      *>        = IX-RK WITH LENGTH 3: three positions BB0 run past IX-B
      *>        into IX-A (GR17 a) moves the relevant parts of the record
      *>        area); only BB01 begins BB0. (By bytes: 00 42 00 begins
      *>        BA03 -> REC3.)
      *>   L4 23   IX-B = N"AC", LENGTH 2: no key begins AC, invalid key.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1099RN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "pb1099rn.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-RK SOURCE IS IX-B IX-A
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 IX-A    PIC N(2).
          05 IX-DATA PIC X(4).
          05 IX-B    PIC N(2).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT IXF
           MOVE N"01" TO IX-A
           MOVE "REC1" TO IX-DATA
           MOVE N"BB" TO IX-B
           WRITE IX-REC INVALID KEY CONTINUE END-WRITE
           DISPLAY "W1 " FS
           MOVE N"02" TO IX-A
           MOVE "REC2" TO IX-DATA
           MOVE N"AB" TO IX-B
           WRITE IX-REC INVALID KEY CONTINUE END-WRITE
           DISPLAY "W2 " FS
           MOVE N"03" TO IX-A
           MOVE "REC3" TO IX-DATA
           MOVE N"BA" TO IX-B
           WRITE IX-REC INVALID KEY CONTINUE END-WRITE
           DISPLAY "W3 " FS
           CLOSE IXF

           OPEN INPUT IXF
           MOVE N"B" TO IX-B
           START IXF KEY IS = IX-RK WITH LENGTH 1
               INVALID KEY CONTINUE END-START
           DISPLAY "L1 " FS
           READ IXF NEXT AT END CONTINUE END-READ
           DISPLAY "L1 " FS " " IX-DATA

           MOVE N"A" TO IX-B
           START IXF KEY IS > IX-RK WITH LENGTH 1
               INVALID KEY CONTINUE END-START
           DISPLAY "L2 " FS
           READ IXF NEXT AT END CONTINUE END-READ
           DISPLAY "L2 " FS " " IX-DATA

           MOVE N"BB" TO IX-B
           MOVE N"0Z" TO IX-A
           START IXF KEY IS = IX-RK WITH LENGTH 3
               INVALID KEY CONTINUE END-START
           DISPLAY "L3 " FS
           READ IXF NEXT AT END CONTINUE END-READ
           DISPLAY "L3 " FS " " IX-DATA

           MOVE N"AC" TO IX-B
           START IXF KEY IS = IX-RK WITH LENGTH 2
               INVALID KEY CONTINUE END-START
           DISPLAY "L4 " FS
           CLOSE IXF
           GOBACK.
END PROGRAM PB1099RN.
*>--- test
*> id: start-length-standard-below-2002
*> rules: [GR-14.9.41.4-14]
*>---
      *> The OPTIONS paragraph (ARITHMETIC IS STANDARD) is a COBOL-2002
      *> introduction, so COBOL-85 refuses the program that the 2002
      *> golden start-length-standard-sdidi-amount accepts (COBOL0900).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STARTSB.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
*>--- test
*> id: start-length-standard-sdidi-amount
*> rules: [GR-14.9.41.4-14]
*> accept: [2002]
*>---
      *> START WITH LENGTH arithmetic-expression-1 under ARITHMETIC IS
      *> STANDARD (kb/Work PB5619): the count is a standard
      *> intermediate value, tested as it is.
      *> §2002:14.8.37.3 GR14: "If arithmetic-expression-1 does not
      *> evaluate to a positive non-zero integer that is less than or
      *> equal to the length of the associated key, the I-O status
      *> value in the file connector referenced by file-name-1 is set
      *> to '23', the invalid key condition exists, and the execution
      *> of the START statement is unsuccessful."
      *> The file holds AB01 and AB02; the prime key is 4 characters.
      *> T1 count = 1 + 1/10**20 (21 digits, inside the 32-digit
      *>    standard intermediate): not an integer -> '23'.
      *> T2 count = 10 ** 40: an integer greater than the key's 4 ->
      *>    '23' (not a size error that ends the run unit).
      *> T3 count = 1 + 1 = 2: an integer, 1 <= 2 <= 4 -> '00'.
      *> T4 count = 0 - 1: not positive -> '23'.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STARTSD.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "startsd.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY
               FILE STATUS IS ST1.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 IX-KEY PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST1 PIC XX.
       01 ONE PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT IXF
           MOVE "AB01" TO IX-KEY WRITE IX-REC
           MOVE "AB02" TO IX-KEY WRITE IX-REC
           CLOSE IXF
           OPEN INPUT IXF
           MOVE "AB01" TO IX-KEY
           START IXF KEY IS EQUAL TO IX-KEY
               WITH LENGTH ONE + ONE / 100000000000000000000
               INVALID KEY DISPLAY "T1=INVALID " ST1
               NOT INVALID KEY DISPLAY "T1=OK " ST1
           END-START
           START IXF KEY IS EQUAL TO IX-KEY WITH LENGTH 10 ** 40
               INVALID KEY DISPLAY "T2=INVALID " ST1
               NOT INVALID KEY DISPLAY "T2=OK " ST1
           END-START
           START IXF KEY IS EQUAL TO IX-KEY WITH LENGTH ONE + ONE
               INVALID KEY DISPLAY "T3=INVALID " ST1
               NOT INVALID KEY DISPLAY "T3=OK " ST1
           END-START
           START IXF KEY IS EQUAL TO IX-KEY WITH LENGTH 0 - ONE
               INVALID KEY DISPLAY "T4=INVALID " ST1
               NOT INVALID KEY DISPLAY "T4=OK " ST1
           END-START
           CLOSE IXF
           GOBACK.
END PROGRAM STARTSD.
*>--- test
*> id: pb353-start-first-unbindable-file-names-its-edition
*> rules: [GR-14.9.41.4-20, GR-14.9.41.4-21]
*> portable: unverified
*>---
      *> kb/Work PB353. An edition gate keyed on a BOUND NODE'S SHAPE is silently un-gated on every path
      *> that bails out before the node is built: a written construct's PARSE node is always present, but
      *> the bound node it would have produced is dropped (BoundUnsupported / BoundNop) the moment the
      *> binder refuses the statement, so an introduction gate must fire on RECOGNITION. Each program in
      *> this family violates a SECOND rule as well, so the binder refuses it before the bound node exists;
      *> a per-edition compiler must still name the edition of the post-85 construct that was WRITTEN.
      *> Measured before the fix: each of these reported its other error ALONE at --std 85.
      *> HERE: 14.9.41.2 prints FIRST / LAST / KEY as ONE general format, and 14.9.41.3 SR2 ("If the
      *> organization of the file referenced by file-name-1 is sequential, either the FIRST or the LAST
      *> phrase shall be specified") makes the phrase MANDATORY on a sequential file rather than
      *> different there - so the FIRST/LAST introduction cannot depend on anything the binder resolves.
      *> This file-name resolves to a SORT-MERGE file, which 13.4.6.3 SR3 ("File-name-1 shall not be
      *> specified in an input-output statement") forbids to START, so BindStart returns before
      *> KeyedStartMode.First is ever assigned.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB353N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SDF ASSIGN TO "pb353n1.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS SD-KEY.
       DATA DIVISION.
       FILE SECTION.
       SD SDF.
       01 SD-REC.
          05 SD-KEY PIC X(4).
          05 SD-VAL PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           START SDF FIRST
           STOP RUN.
*>--- test
*> id: pb236-start-relative-no-relative-key
*> rules: [GR-14.9.41.4-8]
*> portable: unverified
*>---
*> kb/Work PB236 - ISO 14.9.41.4 GR8: "If the KEY phrase is omitted, the START statement behaves as though
*> KEY IS EQUAL TO data-name-1 had been specified, where data-name-1 is the name of the key specified in the
*> RELATIVE KEY clause associated with file-name-1."
*> RNK is a relative file in ACCESS SEQUENTIAL with NO RELATIVE KEY clause, which 12.4.5.13 permits - it
*> imposes no requirement to write the clause, and the compiler requires it only for random/dynamic access.
*> So the SOURCE is legal and GR8's substitution has NO OPERAND: there is no data-name-1 to compare, and the
*> standard gives the statement no meaning. ISO 4.2.2's last paragraph leaves flagging a general rule to the
*> implementor ("An implementation may, but is not required to, flag violations of such rules"); the
*> alternative to flagging is emitting code that cannot work, so WiseOwl COBOL flags it, in the SAME COBOL0862
*> channel the method already uses for SR1/SR3/SR5/SR6/SR8. Before PB236 it compiled clean and aborted the
*> run unit with NotImplementedCobolFeatureException.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB236STRTNRK.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RNK ASSIGN TO "pb236strtnrk.dat"
        ORGANIZATION IS RELATIVE
        ACCESS MODE IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD RNK.
01 R-REC PIC X(20).
PROCEDURE DIVISION.
MAIN.
    OPEN INPUT RNK.
    START RNK INVALID KEY CONTINUE END-START.
    CLOSE RNK.
    STOP RUN.
*>--- test
*> id: pb352-start-sequential-key-phrase
*> rules: [SR-14.9.41.3-2]
*> portable: unverified
*>---
*> ISO 1989:2023 14.9.41.3 SR2 - the KEY-phrase arm of the same rule. SR2 requires FIRST or LAST on a
*> sequential-organization file, and the general format admits at most ONE of FIRST / KEY / LAST, so a
*> KEY phrase here is the same violation as the bare form and shall be reported the same way. The
*> pairing matters: SR2's two spellings used to share ONE early return that reported neither.
IDENTIFICATION DIVISION.
PROGRAM-ID. P352KYPH.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SQF ASSIGN TO "p352kyph.dat"
        ORGANIZATION IS SEQUENTIAL
        ACCESS MODE IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD SQF.
01 SQ-REC PIC X(5).
PROCEDURE DIVISION.
MAIN.
    OPEN INPUT SQF
    START SQF KEY IS = SQ-REC END-START
    CLOSE SQF
    STOP RUN.
*>--- test
*> id: pb352-start-sequential-no-phrase
*> rules: [SR-14.9.41.3-2]
*> portable: unverified
*>---
*> ISO 1989:2023 14.9.41.3 SR2 - "If the organization of the file referenced by file-name-1 is
*> sequential, either the FIRST or the LAST phrase shall be specified." The general format makes
*> FIRST / KEY / LAST mutually exclusive alternatives of ONE plain bracket (rendered from the printed
*> page - the bracket is optional and at most one alternative is chosen), so on a sequential file the
*> bare START violates SR2 outright. Until kb/Work PB352 this compiled clean and then aborted the run
*> unit with a .NET stack trace, under a message that cited SR2 as the reason for refusing what SR2
*> permits.
IDENTIFICATION DIVISION.
PROGRAM-ID. P352NOPH.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SQF ASSIGN TO "p352noph.dat"
        ORGANIZATION IS SEQUENTIAL
        ACCESS MODE IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD SQF.
01 SQ-REC PIC X(5).
PROCEDURE DIVISION.
MAIN.
    OPEN INPUT SQF
    START SQF END-START
    CLOSE SQF
    STOP RUN.
*>--- test
*> id: pb333-start-not-or-equal-operator
*> rules: [SR-14.9.41.3-3, FMT-14.9.41.2]
*> portable: unverified
*>---
*> ISO 1989:2023 14.9.41.3 SR3 - relational-operator "is a relational operator specified in the
*> general-relation format of 8.8.4.2, Simple relation conditions, with the exception of the
*> relational operators 'IS NOT EQUAL TO' or 'IS NOT='". 8.8.4.2.2 Format 1 prints the optional NOT
*> on GREATER THAN, >, LESS THAN, <, EQUAL TO and = ONLY: IS LESS THAN OR EQUAL TO carries no NOT
*> bracket, so NOT LESS THAN OR EQUAL TO is not an alternative of the format and SR3 forbids it in
*> a START. The compiler used to accept it and fold it into '>' (kb/Work PB333). Since kb/Work PB1034 the
*> operator rule every condition shares carries the printed alternatives only, so this spelling no longer
*> parses (a syntax error, COBOL5506 since PB4301) in a START or anywhere else; the NOT EQUAL exclusion of SR3 stays START's own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB333NEG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "pb333neg.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 IX-KEY PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT IXF
           START IXF KEY IS NOT LESS THAN OR EQUAL TO IX-KEY
               INVALID KEY DISPLAY "INVALID"
           END-START
           CLOSE IXF
           STOP RUN.
