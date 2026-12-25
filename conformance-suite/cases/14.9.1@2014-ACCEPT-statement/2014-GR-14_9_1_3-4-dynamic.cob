      *>--- conformance-case
      *> id: 2014-GR-14_9_1_3-4-dynamic
      *> rules: [2014-GR-14.9.1.3-4]
      *> accept: [2014]
      *> requires: [A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *> stdin: 2014-GR-14_9_1_3-4-dynamic.in
      *>---
      *> §2014:14.9.1.3 GR4 b (ACCEPT, format 1): "If the size of the
      *> transferred data exceeds the size of the receiving data item",
      *> its leftmost characters are stored, and "If identifier-1
      *> references a zero-length item, all the characters of the
      *> transferred data are ignored."
      *> NOT PORTABLE: the size of a transfer is the implementor's
      *> (GR2). That of WiseOwl COBOL to an item of this kind is the
      *> line as entered (docs/conformance/7/DOC-A.1-5.md). The first
      *> two lines have 6 characters, more than the 4 that D and E can
      *> hold. D has a content and keeps the leftmost 4. E is of length
      *> zero (§2014:8.5.4 item 4) and takes none. The third line has 3
      *> characters, which E can hold, so they are its content, though
      *> E is still empty (§2014:8.5.1.7.3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACGR4D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC X DYNAMIC LENGTH LIMIT 4 VALUE "xy".
       01 E PIC X DYNAMIC LENGTH LIMIT 4.
       01 L PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           ACCEPT D.
           MOVE FUNCTION LENGTH (D) TO L.
           DISPLAY "NONEMPTY [" D "]" L.
           ACCEPT E.
           MOVE FUNCTION LENGTH (E) TO L.
           DISPLAY "EMPTY    [" E "]" L.
           ACCEPT E.
           MOVE FUNCTION LENGTH (E) TO L.
           DISPLAY "EMPTY 3  [" E "]" L.
           STOP RUN.
