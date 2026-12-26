      *>--- conformance-case
      *> id: 2014-SR-8_4_2_11_2-7-legal
      *> rules: [2014-SR-8.4.2.11.2-7, SR-8.4.3.11.3-6]
      *> accept: {from: 2014}
      *> requires: [A.4.4, A.4.5]
      *> source-format: fixed
      *>---
      *> §2014:8.4.2.11.2 SR7 (§2023:8.4.3.11.3 SR6): "Identifier-1
      *> shall not reference a dynamic-length elementary item, an element
      *> of a dynamic-capacity table, an item subordinate to a
      *> dynamic-capacity table, or an item subordinate to a group that
      *> contains a dynamic-length elementary item." DR is the group
      *> itself that contains such an item, and F1 an item of a record
      *> without one: neither is named by the rule.
      *> Fails if a compiler refuses the address of every item of a
      *> record that has a dynamic-length item, the record included.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSR7E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  DR.
           05 D1 PIC X DYNAMIC LENGTH.
           05 D2 PIC X(4).
       01  DT.
           05 TE PIC X(4) OCCURS DYNAMIC CAPACITY IN TC.
       01  GT.
           05 TG OCCURS DYNAMIC CAPACITY IN TGC.
              10 TG-A PIC X(4).
       01  F1 PIC X(4).
       01  P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET P TO ADDRESS OF F1
           SET P TO ADDRESS OF DR
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM PSR7E.
