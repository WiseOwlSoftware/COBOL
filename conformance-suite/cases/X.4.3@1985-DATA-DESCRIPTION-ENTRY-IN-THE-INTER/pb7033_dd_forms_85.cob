      *>--- conformance-case
      *> id: pb7033_dd_forms_85
      *> rules: [1985-FMT-X.4.3.2, 1985-SR-X.4.3.3-1, 2014-FMT-13.16.1,
      *>    2014-FMT-13.18.38.1, 2014-FMT-13.18.55.1,
      *>    1985-FMT-VI.5.3.2, 1985-FMT-VI.5.13.2, 1985-SR-VI.5.8.3-11,
      *>    2002-SR-13.16.36.2-6, 2014-SR-13.18.38.2-6,
      *>    SR-13.18.38.3-6, 1985-SR-VI.5.8.3-3, 2002-SR-13.16.36.2-3,
      *>    2014-SR-13.18.38.2-3, SR-13.18.38.3-3]
      *> accept: {from: 85}
      *> requires: [A.3-15, A.3-23]
      *> source-format: fixed
      *>---
      *> §1985:X.4.3.2 prints the data description entry with every
      *> clause optional but the level-number: EXTERNAL and GLOBAL with
      *> and without IS, REDEFINES, PICTURE and PIC with and without
      *> IS, USAGE IS with each of BINARY, COMPUTATIONAL, COMP, DISPLAY,
      *> INDEX and PACKED-DECIMAL, SIGN IS LEADING and TRAILING with and
      *> without SEPARATE CHARACTER, OCCURS with TIMES, ASCENDING and
      *> DESCENDING KEY, INDEXED BY, OCCURS TO DEPENDING ON,
      *> SYNCHRONIZED and SYNC with LEFT and RIGHT, JUSTIFIED and JUST
      *> with RIGHT, BLANK WHEN ZERO and VALUE IS. Each entry below is
      *> written in a form with some optional words and the next entry
      *> in a form without them, and each line the program shows names
      *> the group it tests and holds only when the entry has the
      *> meaning of its clauses: a table entry indexed by the
      *> index-name its INDEXED BY phrase declares, the key words
      *> standing before the data-names, a right-justified receiving
      *> item ("   ab"), a blank-when-zero item the program sets to
      *> zero and moves to an alphanumeric item ("   ") and a BLANK
      *> ZERO item holding five ("005").
      *> The legs fail if an entry is refused or a line is not shown.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7033-DD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FILLER PIC X VALUE "-".
       01  DEXT EXTERNAL PIC X(3).
       01  DGL IS GLOBAL PIC IS X(3) VALUE IS "GLB".
       01  DEXG IS EXTERNAL IS GLOBAL PICTURE X(2).
       01  DBASE PIC X(4) VALUE "BASE".
       01  DRED REDEFINES DBASE PIC X(4).
       01  DNL PIC S9(3) USAGE IS DISPLAY
               SIGN IS LEADING SEPARATE CHARACTER VALUE IS 12.
       01  DNT PIC S9(3) DISPLAY SIGN TRAILING SEPARATE VALUE 7.
       01  DNC PIC S9(3) LEADING VALUE 5.
       01  DNK PIC S9(3) TRAILING SEPARATE VALUE 6.
       01  DB1 PIC 9(4) USAGE BINARY VALUE 7.
       01  DB2 PIC 9(4) COMPUTATIONAL VALUE 8.
       01  DB3 PIC 9(4) USAGE IS COMP VALUE 9.
       01  DPK PIC 9(3) USAGE PACKED-DECIMAL VALUE 10.
       01  DPD PIC 9(3) PACKED-DECIMAL VALUE 11.
       01  DIX1 USAGE IS INDEX.
       01  DIX2 INDEX.
       01  DTBL.
           05  ENT OCCURS 3 TIMES ASCENDING KEY IS EK
               DESCENDING KEY EK2 INDEXED BY IA IB.
               10  EK PIC 9.
               10  EK2 PIC 9.
       01  CNT PIC 9 VALUE 3.
       01  DTB2.
           05  ENT2 PIC 9 OCCURS 4 ASCENDING ENT2 INDEXED IX9.
       01  DTB3.
           05  ENT3 OCCURS 2 TO 4 TIMES DEPENDING ON CNT
               ASCENDING KEY IS EK5 DESCENDING KEY EK5B
               INDEXED BY IX3 IX3B.
               10  EK5 PIC 9.
               10  EK5B PIC 9.
       01  DTB4.
           05  ENT4 PIC 9 OCCURS 2 TO 4 DEPENDING CNT
               DESCENDING KEY IS ENT4 INDEXED BY IX4.
       01  DSY1 PIC X(2) SYNCHRONIZED LEFT VALUE "ab".
       01  DSY2 PIC 9(4) COMP SYNC RIGHT VALUE 3.
       01  DSY3 PIC X SYNC VALUE "c".
       01  DJ1 PIC X(5) JUSTIFIED RIGHT.
       01  DJ2 PIC X(5) JUST.
       01  DBL PIC 9(3) BLANK WHEN ZERO VALUE ZERO.
       01  DBW PIC 9(3) BLANK ZERO.
       01  DOUT PIC X(5).
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           MOVE "ext" TO DEXT.
           MOVE "ab" TO DEXG.
           IF DEXT = "ext" AND DGL = "GLB" AND DEXG = "ab"
               DISPLAY "D1 external and global ok".
           IF DRED = "BASE"
               DISPLAY "D2 redefines ok".
           IF DNL = 12 AND DNT = 7 AND DNC = 5 AND DNK = 6
               DISPLAY "D3 sign forms ok".
           IF DB1 = 7 AND DB2 = 8 AND DB3 = 9 AND DPK = 10 AND DPD = 11
               DISPLAY "D4 usage forms ok".
           MOVE "192837" TO DTBL.
           SET IA TO 2.
           SET IB TO IA.
           IF EK (IA) = 2 AND EK2 (IB) = 8
               DISPLAY "D6 table entry ok".
           SET IA TO 2.
           SET DIX1 TO IA.
           SET DIX2 TO DIX1.
           SET IB TO DIX2.
           IF EK (IB) = 2
               DISPLAY "D5 index usage ok".
           MOVE "5873" TO DTB2.
           SET IX9 TO 2.
           IF ENT2 (IX9) = 8
               DISPLAY "D7 table with index ok".
           MOVE "112233" TO DTB3(1:6).
           SET IX3 TO 3.
           SET IX3B TO IX3.
           IF EK5 (IX3) = 3 AND EK5B (IX3B) = 3
               DISPLAY "D8 depending table ok".
           MOVE "987" TO DTB4(1:3).
           SET IX4 TO 2.
           IF ENT4 (IX4) = 8
               DISPLAY "D9 depending table short ok".
           IF DSY1 = "ab" AND DSY2 = 3 AND DSY3 = "c"
               DISPLAY "D10 synchronized ok".
           MOVE 5 TO DBW.
           MOVE "ab" TO DJ1.
           MOVE "cd" TO DJ2.
           MOVE DJ1 TO DOUT.
           DISPLAY "D11 [" DOUT "]".
           MOVE DJ2 TO DOUT.
           DISPLAY "D12 [" DOUT "]".
           MOVE SPACE TO DOUT.
           MOVE 0 TO DBL.
           MOVE DBL TO DOUT(1:3).
           DISPLAY "D13 [" DOUT "]".
           MOVE DBW TO DOUT.
           DISPLAY "D14 [" DOUT "]".
           STOP RUN.
