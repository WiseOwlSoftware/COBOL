      *>--- conformance-case
      *> id: address-of-an-item-in-a-subgroup-beside-a-dynamic-length-item
      *> rules: [2014-SR-8.4.2.11.2-7, SR-8.4.3.11.3-6]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: address-of-an-item-in-a-subgroup-beside-a-dynamic-length-item-control
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.11.3 SR6 (§2014:8.4.2.11.2 SR7): "Identifier-1
      *> shall not reference a dynamic-length elementary item, an
      *> element of a dynamic-capacity table, an item subordinate to a
      *> dynamic-capacity table, or an item subordinate to a group that
      *> contains a dynamic-length elementary item." D0 is subordinate
      *> to DR, which contains the dynamic-length item D1; the group
      *> directly above D0, G1, has no such item. Fails if only the
      *> entries of the group directly above the item are looked at.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3P7AS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DR.
          05 G1.
             10 D0 PIC X(4) VALUE "ABCD".
          05 D1 PIC X DYNAMIC LENGTH.
       01 FR.
          05 G2.
             10 F0 PIC X(4) VALUE "EFGH".
          05 F1 PIC X.
       01 B PIC X(4) BASED.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
<<         SET P TO ADDRESS OF D0
           SET ADDRESS OF B TO P
           DISPLAY B
           STOP RUN.
