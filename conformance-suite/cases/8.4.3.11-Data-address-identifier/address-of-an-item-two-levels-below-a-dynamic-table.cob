      *>--- conformance-case
      *> id: address-of-an-item-two-levels-below-a-dynamic-table
      *> rules: [2014-SR-8.4.2.11.2-7, SR-8.4.3.11.3-6]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: address-of-an-item-two-levels-below-a-dynamic-table-control
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.11.3 SR6 (§2014:8.4.2.11.2 SR7): "Identifier-1
      *> shall not reference a dynamic-length elementary item, an
      *> element of a dynamic-capacity table, an item subordinate to a
      *> dynamic-capacity table, or an item subordinate to a group that
      *> contains a dynamic-length elementary item." TG-B is
      *> subordinate to the group TG-G of the table TG. Fails if the
      *> OCCURS DYNAMIC clause is looked for on the item and on the
      *> group directly above it only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3P7AT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GT.
          05 TG OCCURS DYNAMIC CAPACITY IN TGC.
             10 TG-G.
                15 TG-B PIC X(4).
       01 FT.
          05 TF OCCURS 2 TIMES.
             10 TF-G.
                15 TF-B PIC X(4).
       01 B PIC X(4) BASED.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCD" TO TG-B(1)
           MOVE "EFGH" TO TF-B(1)
<<         SET P TO ADDRESS OF TG-B(1)
           SET ADDRESS OF B TO P
           DISPLAY B
           STOP RUN.
