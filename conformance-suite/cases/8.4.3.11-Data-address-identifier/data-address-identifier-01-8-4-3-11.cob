      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: address_of_qualified
      *> rules: [GR-8.4.3.11.4-1, FMT-8.4.3.11.2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:8.4.3.11 ADDRESS OF with qualified and subscripted
      *> operands (2002). GR1: the address-identifier references the
      *> address of THE data item — a qualified operand resolves through
      *> §2023:8.4.2.2 qualification; a subscripted operand addresses the
      *> OCCURRENCE (a table lays its occurrences end-to-end in the
      *> record's storage). Each taken address is re-based onto a BASED
      *> view (§2023:14.9.39 F7 / §2023:13.18.5.4 GR2-4) and read back — the DISPLAY
      *> content proves the address landed on the right storage.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDROFQP10PT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-REC.
          05 W-HEAD PIC X(4) VALUE "HEAD".
          05 W-TAB.
             10 T-ENT PIC X(3) OCCURS 3.
          05 W-TAIL PIC X(4) VALUE "TAIL".
       01 W-I    PIC 9.
       01 W-PTR  USAGE POINTER.
       01 V-3 BASED PIC X(3).
       01 V-4 BASED PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           MOVE "AAA" TO T-ENT(1).
           MOVE "BBB" TO T-ENT(2).
           MOVE "CCC" TO T-ENT(3).
      *> A qualified operand (§2023:8.4.2.2).
           SET W-PTR TO ADDRESS OF W-HEAD OF W-REC.
           SET ADDRESS OF V-4 TO W-PTR.
           DISPLAY "QUAL=" V-4.
      *> A subscripted operand — the SECOND occurrence's address.
           SET W-PTR TO ADDRESS OF T-ENT(2).
           SET ADDRESS OF V-3 TO W-PTR.
           DISPLAY "SUB2=" V-3.
      *> A data-item subscript.
           MOVE 3 TO W-I.
           SET W-PTR TO ADDRESS OF T-ENT(W-I).
           SET ADDRESS OF V-3 TO W-PTR.
           DISPLAY "SUBV=" V-3.
      *> Qualified AND subscripted.
           SET W-PTR TO ADDRESS OF T-ENT OF W-TAB(1).
           SET ADDRESS OF V-3 TO W-PTR.
           DISPLAY "QSUB=" V-3.
           GOBACK.
       END PROGRAM ADDROFQP10PT.
      *>--- test
      *> id: gn1-data-address-receiving-initialize
      *> rules: [SR-8.4.3.11.3-5]
      *> portable: unverified
      *>---
      *> ISO §2023:8.4.3.11.3 SR5 — ADDRESS OF identifier-1 as the receiving
      *> operand of INITIALIZE.
      *> SR5: "This identifier format shall not be specified as a
      *>   receiving operand."
      *>   cite.py --check 8.4.3.11.3 "This identifier format shall not
      *>     be specified as a receiving operand" -> OK §2023:8.4.3.11.3 SR5
      *> Why SR5 is the ONLY rule broken: INITIALIZE accepts an
      *> identifier-1 "of class ... pointer" (§2023:14.9.20.3 SR1, cite.py
      *> OK), ADDRESS OF W is of class pointer (§2023:8.4.3.11.4 GR1,
      *> cite.py OK), and "The data item referenced by identifier-1 is
      *> the receiving operand" (§2023:14.9.20.3 SR7, cite.py OK). W is
      *> BASED, so ADDRESS OF W satisfies every other §2023:8.4.3.11.3 rule.
      *> Measured control: the same program with INITIALIZE P (P a
      *> data-pointer item) compiles and runs at 2002 and 2023.
      *> Expected: REJECTED, at every edition with
      *> data-address-identifiers, by SR5 itself (COBOL3979, the
      *> receiving chokepoint's form table, kb/Work PB1551) - it was a
      *> parse error re-coded to 8.9 (COBOL0901).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GN1AB2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 V PIC X(4) VALUE "ABCD".
       01 W PIC X(4) BASED.
       PROCEDURE DIVISION.
       MAIN.
           SET P TO ADDRESS OF V
           SET ADDRESS OF W TO P
           INITIALIZE ADDRESS OF W
           DISPLAY W
           GOBACK.
      *>--- test
      *> id: gn1-data-address-receiving-set-up-by
      *> rules: [SR-8.4.3.11.3-5]
      *> portable: unverified
      *>---
      *> ISO §2023:8.4.3.11.3 SR5 — ADDRESS OF identifier-1 as the receiving
      *> operand of SET Format 10 (data-pointer-arithmetic).
      *> SR5: "This identifier format shall not be specified as a
      *>   receiving operand."
      *>   cite.py --check 8.4.3.11.3 "This identifier format shall not
      *>     be specified as a receiving operand" -> OK §2023:8.4.3.11.3 SR5
      *> Why SR5 is the ONLY rule broken: ADDRESS OF W is "a unique data
      *> item of class pointer and category data-pointer" (§2023:8.4.3.11.4
      *> GR1, cite.py OK), and SET Format 10's receiving identifier-9
      *> "shall be of category data-pointer" (§2023:14.9.39.3 SR23, cite.py
      *> OK) - so the category fits and only the receiving position is
      *> forbidden. W is BASED, so ADDRESS OF W satisfies SR1 (working-
      *> storage) and every other §2023:8.4.3.11.3 rule. Measured control:
      *> the same program with SET P UP BY 1 (P a data-pointer item)
      *> compiles at 2002 and 2023. Expected: REJECTED at the UP of the
      *> SET statement, at every edition with data-address-identifiers.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GN1AB1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 V PIC X(4) VALUE "ABCD".
       01 W PIC X(4) BASED.
       PROCEDURE DIVISION.
       MAIN.
           SET P TO ADDRESS OF V
           SET ADDRESS OF W TO P
           SET ADDRESS OF W UP BY 1
           DISPLAY W
           GOBACK.
