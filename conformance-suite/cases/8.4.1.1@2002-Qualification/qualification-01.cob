      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-qual-cd-name-two-cds
      *> rules: [2002-FMT-8.4.1.1.1, 2002-SR-8.4.1.1.2-1, 2002-SR-8.4.1.1.2-4, 2002-SR-8.4.1.2.2-1, 2002-FMT-8.4.2.1.1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> Two output CDs each carry a record with FLD, its condition-name
      *> FLD-YES and a table TAB INDEXED BY TX: every one of those names
      *> is nonunique. Record description entries under an output CD
      *> "implicitly redefine the record area established by the output
      *> CD entry" (§2002:A.1.2.2 SR9), so the cd-name heads each
      *> record's hierarchy.
      *> §2002:8.4.1.1.1 - Formats 1-3 (qualified data-, condition- and
      *> index-name) end in a "file-cd-report-qualifier", IN|OF
      *> file-name-1 | cd-name-1 | report-name-1. Each name below is
      *> qualified by a cd-name, alone or after a data-qualifier.
      *> §2002:8.4.1.1.2 SR1 - "uniqueness shall be established through
      *> a sequence of qualifiers that precludes any ambiguity of
      *> reference": FLD IN CDA, FLD OF RECB OF CDB, FLD IN RECB, TX OF
      *> CDA each name exactly one item (the refusal of an unqualified
      *> FLD is g2-qual-cd-name-ambiguous beside this case).
      *> §2002:8.4.1.1.2 SR4 - qualifiers in the order of "successively
      *> more inclusive levels", and "For a condition-name, the hierarchy
      *> is that of the associated conditional variable": FLD-YES IN FLD
      *> IN RECB IN CDB and FLD-YES OF CDA (the misordered refusal is
      *> g2-qual-cd-name-misordered).
      *> §2002:8.4.1.2.2 SR1 - the base of a subscripted reference is a
      *> qualified-data-name as 8.4.1.1 defines it, so TAB OF CDA (TX OF
      *> TAB OF CDA) and TAB IN RECB OF CDB (TX IN CDB) are legal.
      *> §2002:8.4.2.1.1 - identifier Format 2 (qualified-data-name-with-
      *> subscripts-1) and Format 3 (reference modification) over the
      *> items of a CD record: Q5.
      *> Expected, from the MOVEs:
      *>   RECA ...... -> FLD IN CDA = YES; RECB ...... -> FLD = NO
      *>   Q1 YES|NO |          the two FLDs are distinct items
      *>   Q2 A-YES B-NO        FLD-YES tests its own CD's FLD
      *>   then FLD IN RECB = YES, FLD OF RECA IN CDA = NO
      *>   Q3 A-NO B-YES
      *>   TX OF CDA = 2, TX IN RECB IN CDB = 3; TAB(TX) receives Q / R,
      *>   TAB IN CDA (1) receives P:
      *>   Q4 [NO PQ.][YESS.R]  (TAB OF RECB (1) receives S)
      *>   Q5 N QR              FLD OF CDA (1:1), TAB OF CDA (2),
      *>                        TAB OF CDB (3)
      *> Each leg can fail: a qualifier resolved to the other CD prints
      *> the other value, a refused qualifier fails the compile, and an
      *> index shared between the CDs moves the wrong TAB element.
      *> The communication facility is obsolete at 2002 (COBOL0903).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2QUAL03.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDA FOR OUTPUT
           DESTINATION COUNT IS DCA
           TEXT LENGTH IS TLA
           STATUS KEY IS SKA
           ERROR KEY IS EKA
           SYMBOLIC DESTINATION IS SDA.
       01  RECA.
           05 FLD PIC X(3).
              88 FLD-YES VALUE "YES".
           05 TAB PIC X OCCURS 3 TIMES INDEXED BY TX.
       CD  CDB FOR OUTPUT
           DESTINATION COUNT IS DCB
           TEXT LENGTH IS TLB
           STATUS KEY IS SKB
           ERROR KEY IS EKB
           SYMBOLIC DESTINATION IS SDB.
       01  RECB.
           05 FLD PIC X(3).
              88 FLD-YES VALUE "YES".
           05 TAB PIC X OCCURS 3 TIMES INDEXED BY TX.
       PROCEDURE DIVISION.
           MOVE "......" TO RECA.
           MOVE "......" TO RECB.
           MOVE "YES" TO FLD IN CDA.
           MOVE "NO " TO FLD OF RECB OF CDB.
           DISPLAY "Q1 " FLD OF CDA "|" FLD IN CDB "|".
           IF FLD-YES OF CDA
               DISPLAY "Q2 A-YES " WITH NO ADVANCING
           ELSE
               DISPLAY "Q2 A-NO " WITH NO ADVANCING
           END-IF.
           IF FLD-YES IN FLD IN RECB IN CDB
               DISPLAY "B-YES"
           ELSE
               DISPLAY "B-NO"
           END-IF.
           MOVE "YES" TO FLD IN RECB.
           MOVE "NO " TO FLD OF RECA IN CDA.
           IF FLD-YES OF FLD OF RECA OF CDA
               DISPLAY "Q3 A-YES " WITH NO ADVANCING
           ELSE
               DISPLAY "Q3 A-NO " WITH NO ADVANCING
           END-IF.
           IF FLD-YES IN CDB
               DISPLAY "B-YES"
           ELSE
               DISPLAY "B-NO"
           END-IF.
           SET TX OF CDA TO 2.
           SET TX IN RECB IN CDB TO 3.
           MOVE "Q" TO TAB OF CDA (TX OF TAB OF CDA).
           MOVE "R" TO TAB IN RECB OF CDB (TX IN CDB).
           MOVE "P" TO TAB IN CDA (1).
           MOVE "S" TO TAB OF RECB (1).
           DISPLAY "Q4 [" RECA "][" RECB "]".
           DISPLAY "Q5 " FLD OF CDA (1:1) " " TAB OF CDA (2)
               TAB OF CDB (3).
           GOBACK.
       END PROGRAM G2QUAL03.
      *>--- test
      *> id: g2-qual-cd-name-ambiguous
      *> rules: [2002-SR-8.4.1.1.2-1]
      *> portable: unverified
      *>---
      *> §2002:8.4.1.1.2 SR1 - "For each nonunique user-defined name
      *> that is explicitly referenced, uniqueness shall be established
      *> through a sequence of qualifiers that precludes any ambiguity of
      *> reference." FLD is defined under CDA and under CDB; the MOVE
      *> names it with no qualifier, so it is ambiguous and refused at
      *> the MOVE. The accepted half, where IN CDA / OF CDB make it
      *> unique, is g2-qual-cd-name-two-cds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2QUAL04.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDA FOR OUTPUT
           DESTINATION COUNT IS DCA
           TEXT LENGTH IS TLA
           STATUS KEY IS SKA
           ERROR KEY IS EKA
           SYMBOLIC DESTINATION IS SDA.
       01  RECA.
           05 FLD PIC X(3).
              88 FLD-YES VALUE "YES".
       CD  CDB FOR OUTPUT
           DESTINATION COUNT IS DCB
           TEXT LENGTH IS TLB
           STATUS KEY IS SKB
           ERROR KEY IS EKB
           SYMBOLIC DESTINATION IS SDB.
       01  RECB.
           05 FLD PIC X(3).
              88 FLD-YES VALUE "YES".
       PROCEDURE DIVISION.
           MOVE "YES" TO FLD.
           STOP RUN.
      *>--- test
      *> id: g2-qual-cd-name-qualifier
      *> rules: [2002-SR-8.4.1.1.2-2, 2002-SR-8.4.1.1.2-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:8.4.1.1.1 - "where file-cd-report-qualifier is" IN/OF
      *> file-name-1 | cd-name-1 | report-name-1: at 2002 a cd-name
      *> qualifies the items of the record description entries that
      *> implicitly redefine its record area (§2002:A.1.2.2 SR9).
      *> §2002:8.4.1.1.2 SR2 - "A name may be qualified even though it
      *> does not need qualification; if there is more than one
      *> combination of qualifiers that ensures uniqueness, then any
      *> such set may be used." A1 is not unique (WREC, CDREC); the
      *> sets IN CDOUT, IN CDREC and OF CDREC IN CDOUT each make it
      *> unique and name the same item (Q1-Q3, Q6). B1 is unique, yet
      *> B1 OF CDOUT, B1 IN CDREC and B1 OF CDREC OF CDOUT qualify it
      *> anyway (Q4). A1 OF WREC still names the working-storage A1
      *> (Q5). A condition-name takes the cd-name qualifier too, its
      *> hierarchy that of its conditional
      *> variable (§2002:8.4.1.1.2 SR4): Q7-Q9.
      *> §2002:8.4.1.1.2 SR3 - "The words IN and OF are equivalent":
      *> A1 OF CDREC IN CDOUT and A1 IN CDREC OF CDOUT (Q1, Q2) and the
      *> mixed condition-name qualifiers (Q7, Q8) agree.
      *> Each leg can fail: a qualifier resolved to the wrong A1 prints
      *> WSA, a refused qualifier fails the compile, a MOVE through
      *> B1 OF CDOUT to another item leaves CDREC without BBB (Q6), and
      *> Q9 prints NO only if A1-YES IN CDOUT tests the CD's A1.
      *> The communication facility is obsolete at 2002 (COBOL0903).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2QUAL01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WREC.
           05 A1 PIC X(3) VALUE "WSA".
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 A1 PIC X(3).
              88 A1-YES VALUE "YES".
           05 B1 PIC X(3).
       PROCEDURE DIVISION.
           MOVE "CDA" TO A1 IN CDOUT.
           MOVE "BBB" TO B1 OF CDOUT.
           DISPLAY "Q1 " A1 OF CDREC IN CDOUT.
           DISPLAY "Q2 " A1 IN CDREC OF CDOUT.
           DISPLAY "Q3 " A1 IN CDREC.
           DISPLAY "Q4 " B1 " " B1 IN CDREC " " B1 OF CDREC OF CDOUT.
           DISPLAY "Q5 " A1 OF WREC.
           DISPLAY "Q6 " CDREC.
           SET A1-YES IN CDOUT TO TRUE.
           IF A1-YES OF A1 OF CDOUT
               DISPLAY "Q7 YES " A1 OF CDREC
           ELSE
               DISPLAY "Q7 NO"
           END-IF.
           IF A1-YES IN A1 OF CDREC IN CDOUT
               DISPLAY "Q8 YES"
           ELSE
               DISPLAY "Q8 NO"
           END-IF.
           MOVE "NO " TO A1 OF CDREC.
           IF A1-YES IN CDOUT
               DISPLAY "Q9 YES"
           ELSE
               DISPLAY "Q9 NO"
           END-IF.
           GOBACK.
       END PROGRAM G2QUAL01.
      *>--- test
      *> id: g2-qual-cd-name-misordered
      *> rules: [2002-SR-8.4.1.1.2-4]
      *> portable: unverified
      *>---
      *> §2002:8.4.1.1.2 SR4 - "Qualifiers shall be specified in the
      *> order of successively more inclusive levels in the hierarchy.
      *> For a condition-name, the hierarchy is that of the associated
      *> conditional variable." FLD-YES OF CDA OF RECA names the cd-name
      *> before the record it contains, so no hierarchy matches it and
      *> the IF is refused. The accepted order is in
      *> g2-qual-cd-name-two-cds (FLD-YES IN FLD IN RECB IN CDB).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2QUAL05.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDA FOR OUTPUT
           DESTINATION COUNT IS DCA
           TEXT LENGTH IS TLA
           STATUS KEY IS SKA
           ERROR KEY IS EKA
           SYMBOLIC DESTINATION IS SDA.
       01  RECA.
           05 FLD PIC X(3).
              88 FLD-YES VALUE "YES".
       CD  CDB FOR OUTPUT
           DESTINATION COUNT IS DCB
           TEXT LENGTH IS TLB
           STATUS KEY IS SKB
           ERROR KEY IS EKB
           SYMBOLIC DESTINATION IS SDB.
       01  RECB.
           05 FLD PIC X(3).
              88 FLD-YES VALUE "YES".
       PROCEDURE DIVISION.
           IF FLD-YES OF CDA OF RECA
               DISPLAY "X"
           END-IF.
           STOP RUN.
      *>--- test
      *> id: g2-qual-linage-counter-two-fds
      *> rules: [2002-SR-8.4.1.1.2-6]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:8.4.1.1.2 SR6 - "LINAGE-COUNTER shall be qualified if more
      *> than one file description entry containing a LINAGE clause has
      *> been specified in the source element." F1 and F2 both carry a
      *> LINAGE clause in this one source element, so every reference
      *> is qualified (Format 7, IN|OF file-name); the unqualified
      *> refusal is g2-qual-linage-counter-two-fds-unqualified, and the
      *> nested-GLOBAL leg (one own LINAGE FD, no qualifier needed) is
      *> pb5166-linage-counter-own-entries-2002.
      *> "A separate LINAGE-COUNTER is supplied for each file"
      *> (§2002:13.16.32.3 GR7a). OPEN OUTPUT sets each to one (GR7d);
      *> a WRITE without ADVANCING adds one (GR7c3), a WRITE AFTER
      *> ADVANCING 4 LINES adds four (GR7c2). The register's size is the
      *> page size's (§2002:8.4.2.13.3 GR1): two digits for 10 and 20.
      *>   F1: 1 + 1 + 1 = 3 -> "L1 03 03" (OF F1, IN F1)
      *>   F2: 1 + 4     = 5 -> "L2 05"
      *>   MOVE LINAGE-COUNTER OF F2 TO N; F2 ahead -> "L3 05 F2-AHEAD"
      *> Each leg can fail: a refused qualifier fails the compile, and a
      *> counter shared between the files or read from the wrong file
      *> prints the other count.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2QUAL06.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "G2QL6A1.TXT".
           SELECT F2 ASSIGN TO "G2QL6A2.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1 LINAGE IS 10 LINES.
       01  R1 PIC X(10).
       FD  F2 LINAGE IS 20 LINES.
       01  R2 PIC X(10).
       WORKING-STORAGE SECTION.
       01  N PIC 99.
       PROCEDURE DIVISION.
           OPEN OUTPUT F1 F2.
           WRITE R1 FROM "A".
           WRITE R1 FROM "B".
           WRITE R2 FROM "C" AFTER ADVANCING 4 LINES.
           DISPLAY "L1 " LINAGE-COUNTER OF F1 " " LINAGE-COUNTER IN F1.
           DISPLAY "L2 " LINAGE-COUNTER IN F2.
           MOVE LINAGE-COUNTER OF F2 TO N.
           IF LINAGE-COUNTER IN F2 > LINAGE-COUNTER OF F1
               DISPLAY "L3 " N " F2-AHEAD"
           ELSE
               DISPLAY "L3 " N " F1-AHEAD"
           END-IF.
           CLOSE F1 F2.
           GOBACK.
       END PROGRAM G2QUAL06.
      *>--- test
      *> id: g2-qual-linage-counter-two-fds-unqualified
      *> rules: [2002-SR-8.4.1.1.2-6]
      *> portable: unverified
      *>---
      *> §2002:8.4.1.1.2 SR6 - "LINAGE-COUNTER shall be qualified if more
      *> than one file description entry containing a LINAGE clause has
      *> been specified in the source element." F1 and F2 both carry a
      *> LINAGE clause in this source element; the MOVE names
      *> LINAGE-COUNTER with no file-name and is refused at that line.
      *> The accepted, qualified half is g2-qual-linage-counter-two-fds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2QUAL07.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "G2QL6B1.TXT".
           SELECT F2 ASSIGN TO "G2QL6B2.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1 LINAGE IS 10 LINES.
       01  R1 PIC X(10).
       FD  F2 LINAGE IS 20 LINES.
       01  R2 PIC X(10).
       WORKING-STORAGE SECTION.
       01  N PIC 99.
       PROCEDURE DIVISION.
           OPEN OUTPUT F1 F2.
           MOVE LINAGE-COUNTER TO N.
           CLOSE F1 F2.
           STOP RUN.
