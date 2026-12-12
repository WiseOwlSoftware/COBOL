      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1137-invoke-zero-length-literal
      *> rules: [SR-14.9.23.3-17]
      *> portable: unverified
      *>---
      *> kb/Work PB1137 - ISO 14.9.23.3 SR17: "Literal-2 shall not be a
      *> zero-length literal."
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1137N4.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1137N4K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB1137N4K.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1137N4K "NEW" RETURNING O.
           INVOKE O "TAKE" USING BY CONTENT "".
           STOP RUN.
       END PROGRAM PB1137N4.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1137N4K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LA PIC X(5).
       PROCEDURE DIVISION USING LA.
           CONTINUE.
       END METHOD TAKE.
       END OBJECT.
       END CLASS PB1137N4K.
      *>--- test
      *> id: l1-invoke-byref-constant-record
      *> rules: [SR-14.9.23.3-20]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.23.3 SR20 — "If identifier-3 does not reference an
      *> address-identifier, identifier-3 is a receiving operand."
      *> (cite.py --check 14.9.23.3 OK, Syntax rule 20.)
      *> DERIVED BEFORE MEASURING. KA is a plain data item, not an
      *> address-identifier, so as a USING argument (identifier-3) it IS
      *> a receiving operand, and every rule barring a receiving operand
      *> applies to it. §2023:13.18.15.3 SR2 (cite.py --check OK, SR 2):
      *> "Neither the data item described by the subject of the entry
      *> nor any data item subordinate to the subject of the entry shall
      *> be specified as a receiving data item" — KA is subordinate to
      *> the CONSTANT RECORD K, so the INVOKE shall be REJECTED. The
      *> argument is otherwise legal: SR9 (a working-storage item), SR5
      *> a) (BY REFERENCE against the BY REFERENCE formal L-A).
      *> ARM: the RESOLVED path (class-name-1 naming a factory method of
      *> a class of the group). The universal arm is the separate
      *> fixture l1-invoke-byref-constant-record-universal.
      *> Editions: INVOKE is COBOL-2002 and CONSTANT RECORD is COBOL-2014, so the rule applies from 2014.
      *> Expected: COBOL1548 (docs/DIAGNOSTICS.md,
      *> constant-as-receiver:
      *> "a data item of a CONSTANT RECORD shall not be specified as a
      *> receiving operand").
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1IV20RA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1IV20RK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT RECORD.
          05 KA PIC X(4) VALUE "AAAA".
       PROCEDURE DIVISION.
       MAIN.
           INVOKE L1IV20RK "PUT" USING BY REFERENCE KA
           DISPLAY KA
           STOP RUN.
       END PROGRAM L1IV20RA.
       IDENTIFICATION DIVISION.
       CLASS-ID. L1IV20RK.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. PUT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC X(4).
       PROCEDURE DIVISION USING L-A.
       P-MAIN.
           MOVE "ZZZZ" TO L-A.
       END METHOD PUT.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       END OBJECT.
       END CLASS L1IV20RK.
      *>--- test
      *> id: l1-invoke-byref-constant-record-universal
      *> rules: [SR-14.9.23.3-20]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.23.3 SR20 — "If identifier-3 does not reference an
      *> address-identifier, identifier-3 is a receiving operand."
      *> (cite.py --check 14.9.23.3 OK, Syntax rule 20.)
      *> THE UNIVERSAL ARM of the same rule as l1-invoke-byref-constant-
      *> record. U is a universal object reference, so the method cannot
      *> be resolved at compile time (SR4 applies only to a
      *> non-universal identifier-1) — but SR20 does not depend on the
      *> receiver: KA is not an address-identifier, so it is a
      *> receiving operand, and
      *> §2023:13.18.15.3 SR2 (cite.py --check OK, SR 2) — "Neither the data
      *> item described by the subject of the entry nor any data item
      *> subordinate to the subject of the entry shall be specified as a
      *> receiving data item" — bars it, because KA is subordinate to
      *> the CONSTANT RECORD K. Statically decidable, so REJECTED at
      *> compile time. BY REFERENCE is the only mode SR6 permits here
      *> ("neither the BY CONTENT nor the BY VALUE phrase shall be
      *> specified"), and SR9 is met (a working-storage item).
      *> Expected: COBOL1548 (docs/DIAGNOSTICS.md,
      *> constant-as-receiver).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1IV20UA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       01 K CONSTANT RECORD.
          05 KA PIC X(4) VALUE "AAAA".
       PROCEDURE DIVISION.
       MAIN.
           INVOKE U "PUT" USING BY REFERENCE KA
           DISPLAY KA
           STOP RUN.
      *>--- test
      *> id: l1-invoke-returning-constant-record
      *> rules: [SR-14.9.23.3-22]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.23.3 SR22 — "Identifier-4 is a receiving operand."
      *> (cite.py --check 14.9.23.3 OK, Syntax rule 22.)
      *> DERIVED BEFORE MEASURING. The RETURNING operand of INVOKE is a
      *> receiving operand (and GR8, cite.py --check 14.9.23.4 OK: "If a
      *> RETURNING phrase is specified, the result of the activated
      *> method is placed into identifier-4"), so every rule barring a
      *> receiving operand applies to it. §2023:13.18.15.3 SR2 (cite.py
      *> --check OK, SR 2): "Neither the data item described by the
      *> subject of the entry nor any data item subordinate to the
      *> subject of the entry shall be specified as a receiving data
      *> item" — KA is subordinate to the CONSTANT RECORD K, so the
      *> INVOKE shall be REJECTED. Otherwise legal: SR11 (a
      *> working-storage item), and KA matches the method's returning
      *> item L-R (PIC X(4)) for §2023:14.8.3 conformance. The method is
      *> named FETCHR, a user-defined word: GET is a reserved word
      *> (§2023:8.9, cite.py OK) and §2023:8.3.2.4.1 (cite.py OK) bars a reserved
      *> word as a user-defined word, so METHOD-ID. GET would be a
      *> syntax error independent of SR22.
      *> ARM: the RESOLVED path (class-name-1 naming a factory method).
      *> The universal arm is l1-invoke-returning-constant-record-
      *> universal.
      *> Expected: COBOL1548 (docs/DIAGNOSTICS.md,
      *> constant-as-receiver).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1IV22RA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1IV22RK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT RECORD.
          05 KA PIC X(4) VALUE "AAAA".
       PROCEDURE DIVISION.
       MAIN.
           INVOKE L1IV22RK "FETCHR" RETURNING KA
           DISPLAY KA
           STOP RUN.
       END PROGRAM L1IV22RA.
       IDENTIFICATION DIVISION.
       CLASS-ID. L1IV22RK.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. FETCHR.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-R PIC X(4).
       PROCEDURE DIVISION RETURNING L-R.
       P-MAIN.
           MOVE "ZZZZ" TO L-R.
       END METHOD FETCHR.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       END OBJECT.
       END CLASS L1IV22RK.
      *>--- test
      *> id: l1-invoke-returning-constant-record-universal
      *> rules: [SR-14.9.23.3-22]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.23.3 SR22 — "Identifier-4 is a receiving operand."
      *> (cite.py --check 14.9.23.3 OK, Syntax rule 22.)
      *> THE UNIVERSAL ARM of the same rule as l1-invoke-returning-
      *> constant-record. U is a universal object reference, so the
      *> method is found only at run time — but SR22 does not depend on
      *> the receiver: identifier-4 is a receiving operand, and
      *> §2023:13.18.15.3 SR2 (cite.py --check OK, SR 2) — "Neither the data
      *> item described by the subject of the entry nor any data item
      *> subordinate to the subject of the entry shall be specified as a
      *> receiving data item" — bars KA, subordinate to the CONSTANT
      *> RECORD K. Statically decidable, so REJECTED at compile time.
      *> SR11 is met (a working-storage item).
      *> Expected: COBOL1548 (docs/DIAGNOSTICS.md,
      *> constant-as-receiver).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1IV22UA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       01 K CONSTANT RECORD.
          05 KA PIC X(4) VALUE "AAAA".
       PROCEDURE DIVISION.
       MAIN.
           INVOKE U "GET" RETURNING KA
           DISPLAY KA
           STOP RUN.
      *>--- test
      *> id: pb1136-invoke-identifier-2-typed-receiver
      *> rules: [SR-14.9.23.3-7]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.23.3 SR7: "Identifier-2 may be specified only when
      *> identifier-1 is a universal object reference."  O is typed
      *> (OBJECT REFERENCE PB1136C6), so the method name held in MA is
      *> refused - a typed receiver binds its method statically from
      *> literal-1 (SR4).  kb/Work PB1136.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1136N6.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1136C6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O  USAGE OBJECT REFERENCE PB1136C6.
       01 MA PIC X(5) VALUE "GREET".
       PROCEDURE DIVISION.
       MAIN.
           INVOKE O MA.
           STOP RUN.
       END PROGRAM PB1136N6.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1136C6 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "HI".
       END METHOD GREET.
       END OBJECT.
       END CLASS PB1136C6.
