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
      *> (GR2). That of WiseOwl COBOL is a line in records of 80
      *> characters (docs/conformance/7/DOC-A.1-5.md), which exceeds
      *> the maximum of D and of E. D has a content and keeps 20
      *> characters. E is of length zero (§2014:8.5.4 item 4) and takes
      *> none. F holds 90 characters, so the transfer does not exceed
      *> it and is its content, though F is empty (§2014:8.5.1.7.3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACGR4D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC X DYNAMIC LENGTH LIMIT 20 VALUE "xy".
       01 E PIC X DYNAMIC LENGTH LIMIT 20.
       01 F PIC X DYNAMIC LENGTH LIMIT 90.
       01 M PIC X DYNAMIC LENGTH LIMIT 20.
       01 L PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           ACCEPT D.
           MOVE FUNCTION LENGTH (D) TO L.
           DISPLAY "NONEMPTY [" D "]" L.
           ACCEPT E.
           MOVE FUNCTION LENGTH (E) TO L.
           DISPLAY "EMPTY    [" E "]" L.
           ACCEPT F.
           MOVE FUNCTION LENGTH (F) TO L.
           DISPLAY "EMPTY 90 [" F (1:7) "]" L.
           MOVE "abc" TO M.
           MOVE FUNCTION LENGTH (M) TO L.
           DISPLAY "MOVE     [" M "]" L.
           STOP RUN.
