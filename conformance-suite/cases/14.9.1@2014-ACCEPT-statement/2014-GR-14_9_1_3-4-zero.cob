      *>--- conformance-case
      *> id: 2014-GR-14_9_1_3-4-zero
      *> rules: [2014-GR-14.9.1.3-4, GR-14.9.1.4-4, 2002-GR-14.8.1.3-4,
      *>    2014-SR-14.9.1.2-6, SR-14.9.1.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> stdin: 2014-GR-14_9_1_3-4-zero.in
      *>---
      *> §2014:14.9.1.3 GR4 (ACCEPT, format 1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACGR4Z.
      *> GR4 b: nothing is stored through a zero-length item. PLAIN
      *> is the same storage, so a stored character shows.
      *> stdin: mnop, rstu, wxyz, one line for each ACCEPT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 PLAIN PIC X(5) VALUE "-----".
       01 REC BASED.
          05 R-CH PIC X OCCURS 0 TO 5 DEPENDING ON N.
       01 X PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           SET ADDRESS OF REC TO ADDRESS OF PLAIN.
           ACCEPT REC.
           DISPLAY "[" PLAIN "]".
           MOVE 2 TO N.
           ACCEPT REC.
           DISPLAY "[" PLAIN "]".
           ACCEPT X.
           DISPLAY "[" X "]".
           STOP RUN.
