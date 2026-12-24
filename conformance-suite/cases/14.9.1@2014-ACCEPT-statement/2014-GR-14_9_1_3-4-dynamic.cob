      *>--- conformance-case
      *> id: 2014-GR-14_9_1_3-4-dynamic
      *> rules: [2014-GR-14.9.1.3-4]
      *> accept: [2014]
      *> requires: [2014-A.4.4]
      *> source-format: fixed
      *> portable: unverified
      *> stdin: 2014-GR-14_9_1_3-4-dynamic.in
      *>---
      *> §2014:14.9.1.3 GR4 (ACCEPT, format 1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACGR4D.
      *> 8.5.1.7.3: the new value becomes the content of an empty
      *> item as of one that is not empty.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC X DYNAMIC LENGTH LIMIT 20 VALUE "xy".
       01 E PIC X DYNAMIC LENGTH LIMIT 20.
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
           MOVE "abc" TO M.
           MOVE FUNCTION LENGTH (M) TO L.
           DISPLAY "MOVE     [" M "]" L.
           STOP RUN.
