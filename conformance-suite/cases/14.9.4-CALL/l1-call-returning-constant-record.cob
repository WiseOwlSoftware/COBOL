      *>--- conformance-case
      *> id: l1-call-returning-constant-record
      *> rules: [SR-14.9.4.3-9, 2014-SR-14.9.4.2-9]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: l1-call-returning-constant-record-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR9 (§2014:14.9.4.2 SR9): "Identifier-3 is a
      *> receiving operand." No part of a constant record may be one
      *> (§2023:13.18.15.3 SR2, §2014:13.18.15.2 SR2). KA is an item of
      *> a constant record. Fails if identifier-3 is not taken as a
      *> receiving operand; the slot of identifier-2 is tested by
      *> pb128-call-constant-by-reference.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1CRETK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT RECORD.
          05 KA PIC 9(4) VALUE 1234.
       01 N PIC 9(4) VALUE 5678.
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL "L1CRETS" RETURNING KA
           IF KA = 1234 AND N = 42 DISPLAY "OK" END-IF
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1CRETS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(4).
       PROCEDURE DIVISION RETURNING L.
       S-P.
           MOVE 42 TO L
           GOBACK.
       END PROGRAM L1CRETS.
       END PROGRAM L1CRETK.
