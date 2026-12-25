      *>--- conformance-case
      *> id: address-of-an-item-two-levels-below-a-constant-record
      *> rules: [2014-SR-8.4.2.11.2-3, SR-8.4.3.11.3-3]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: address-of-an-item-two-levels-below-a-constant-record-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.11.3 SR3 (§2014:8.4.2.11.2 SR3): "Identifier-1
      *> shall not reference a data item that is described with the
      *> CONSTANT RECORD clause, or any data item subordinate to such a
      *> data item."
      *> CR-A is subordinate to CR-G, which is subordinate to the
      *> constant record CR. The control takes the address of OR-A, at
      *> the same level of an ordinary record. Fails if only the item
      *> itself and its own group are looked at.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADCRTW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CR CONSTANT RECORD.
          05 CR-G.
             10 CR-A PIC X(4) VALUE "ABCD".
       01 OREC.
          05 OR-G.
             10 OR-A PIC X(4) VALUE "EFGH".
       01 B PIC X(4) BASED.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         SET P TO ADDRESS OF CR-A
           SET ADDRESS OF B TO P
           DISPLAY B
           STOP RUN.
       END PROGRAM ADCRTW.
