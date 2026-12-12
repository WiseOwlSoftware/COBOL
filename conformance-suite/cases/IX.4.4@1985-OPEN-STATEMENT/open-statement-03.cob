      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-IX_4_4_4-3
      *> rules: [1985-GR-IX.4.4.4-3]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:IX.4.4.4 GR3 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IXOPEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO IXDISK
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IX-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-FILE
           LABEL RECORDS ARE STANDARD.
       01  IX-REC.
           05 IX-KEY  PIC X(4).
           05 IX-DATA PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON IX-FILE.
       ERR-PARA.
           DISPLAY "USE " WS-STAT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT IX-FILE.
           MOVE "0001" TO IX-KEY.
           MOVE "ALPHA1" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE IX-FILE.
           OPEN INPUT IX-FILE.
           READ IX-FILE AT END DISPLAY "NO RECORD".
           DISPLAY IX-REC.
           CLOSE IX-FILE.
           READ IX-FILE AT END DISPLAY "AT END".
           EXIT PROGRAM.
       END PROGRAM IXOPEN.
      *>--- test
      *> id: 1985-GR-IX_4_4_4-3-use-85
      *> rules: [1985-GR-IX.4.4.4-3]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:IX.4.4.4 GR3: "When a file is not in an open mode, no
      *> statement may be executed which references the file, either
      *> explicitly or implicitly" A READ of the file after it was
      *> closed ends with status 47 (§1985:IX.1.3.4 GRL2.5f). A use-
      *> ends-run test (kb/Work PB6888): the one critical status is
      *> shown inside the USE procedure, which ends the run unit with
      *> STOP RUN, so what the implementor does after a critical status
      *> (§1985:IX.1.3.4) decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688813.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO IXDISK
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IX-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-FILE
           LABEL RECORDS ARE STANDARD.
       01  IX-REC.
           05 IX-KEY  PIC X(4).
           05 IX-DATA PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON IX-FILE.
       ERR-PARA.
           DISPLAY "USE " WS-STAT.
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT IX-FILE.
           MOVE "0001" TO IX-KEY.
           MOVE "ALPHA1" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE IX-FILE.
           OPEN INPUT IX-FILE.
           READ IX-FILE AT END DISPLAY "NO RECORD".
           DISPLAY IX-REC.
           CLOSE IX-FILE.
           READ IX-FILE AT END DISPLAY "AT END".
           STOP RUN.
      *>--- test
      *> id: g85_bf24_08
      *> rules: [1985-GR-IX.4.4.4-3]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:IX.4.4.4 GR3 - "When a file is not in an open mode, no
      *> statement may be executed which references the file ...
      *> except for a MERGE statement with the USING or GIVING phrase,
      *> an OPEN statement, or a SORT statement with the USING or
      *> GIVING phrase." The indexed file XF, dynamic access:
      *>   OPEN OUTPUT XF on a not-open file -> 00; K002 BBBB,
      *>   K001 CCCC, K003 AAAA are written (any order in dynamic
      *>   access, §1985:IX.4.9.4 GR15), XF is closed.
      *>   SORT ... ASCENDING KEY SW-VAL USING XF GIVING SQ with both
      *>   not open; it leaves both not open (§1985:XI.4.4.4 GR6), so
      *>   OPEN I-O XF and OPEN INPUT SQ each give 00 (an open file
      *>   gives 41); K002 still reads BBBB; SQ holds the records in
      *>   SW-VAL order: K003AAAA K002BBBB K001CCCC.
      *> Last, the forbidden form: a DELETE on XF after it is closed.
      *> §1985:IX.1.3.4 4h sets I-O status 49 (dynamic access, so the
      *> sequential-access 43 cannot also apply), shown by the USE
      *> procedure (USE-XF=49). A 4x status is critical, so what
      *> follows the USE procedure is the implementor's; nothing after
      *> it is displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2408.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "g85bf2408x.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS XF-KEY
               FILE STATUS IS ST-X.
           SELECT SQ ASSIGN TO "g85bf2408s.dat"
               FILE STATUS IS ST-S.
           SELECT SW ASSIGN TO "g85bf2408w.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  XF.
       01  XF-REC.
           05 XF-KEY PIC X(4).
           05 XF-VAL PIC X(4).
       FD  SQ.
       01  SQ-REC PIC X(8).
       SD  SW.
       01  SW-REC.
           05 SW-K   PIC X(4).
           05 SW-VAL PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST-X PIC XX.
       01  ST-S PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       X-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON XF.
       X-ERR-PARA.
           DISPLAY "USE-XF=" ST-X.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT XF.
           DISPLAY "OPEN-XF=" ST-X.
           MOVE "K002BBBB" TO XF-REC.
           WRITE XF-REC INVALID KEY DISPLAY "W1-INVALID".
           MOVE "K001CCCC" TO XF-REC.
           WRITE XF-REC INVALID KEY DISPLAY "W2-INVALID".
           MOVE "K003AAAA" TO XF-REC.
           WRITE XF-REC INVALID KEY DISPLAY "W3-INVALID".
           CLOSE XF.
           SORT SW ON ASCENDING KEY SW-VAL USING XF GIVING SQ.
           OPEN I-O XF.
           DISPLAY "OPEN-XF2=" ST-X.
           MOVE "K002" TO XF-KEY.
           READ XF INVALID KEY DISPLAY "R2-INVALID".
           DISPLAY "XF2=" XF-REC.
           CLOSE XF.
           OPEN INPUT SQ.
           DISPLAY "OPEN-SQ=" ST-S.
           READ SQ AT END DISPLAY "SQ-EOF-EARLY".
           DISPLAY "SQ1=" SQ-REC.
           READ SQ AT END DISPLAY "SQ-EOF-EARLY".
           DISPLAY "SQ2=" SQ-REC.
           READ SQ AT END DISPLAY "SQ-EOF-EARLY".
           DISPLAY "SQ3=" SQ-REC.
           READ SQ AT END DISPLAY "SQ-EOF".
           CLOSE SQ.
           MOVE "K001" TO XF-KEY.
           DELETE XF RECORD.
           EXIT PROGRAM.
       END PROGRAM G85BF2408.
      *>--- test
      *> id: g85_bf24_09
      *> rules: [1985-GR-IX.4.4.4-4]
      *> accept: [85]
      *>---
      *> §1985:IX.4.4.4 GR4 - "An OPEN statement must be successfully
      *> executed prior to the execution of any of the permissible
      *> input-output statements", and in Table 2 an 'X' means the
      *> statement, in that access mode, "may be used with the open
      *> mode given at the top of the column". Every X cell of Table 2
      *> is executed after a successful OPEN in its mode, and each
      *> shows successful completion, 00 (§1985:IX.1.3.4), with the
      *> records it produces read back:
      *>   Sequential: READ (Input, I-O), WRITE (Output, Extend),
      *>     REWRITE (I-O), START (Input, I-O), DELETE (I-O).
      *>   Random: READ (Input, I-O), WRITE (Output, I-O),
      *>     REWRITE (I-O), DELETE (I-O).
      *>   Dynamic: READ (Input, I-O), WRITE (Output, I-O),
      *>     REWRITE (I-O), START (Input, I-O), DELETE (I-O).
      *> Blank cells are not executed: a 4x status is critical and
      *> 1985 leaves what follows it to the implementor
      *> (§1985:IX.1.3.4), and the Sequential I-O WRITE cell has no
      *> status the 1985 list assigns it.
      *> Sequential access writes keys in ascending order and the
      *> Extend WRITE uses a key above every key in the file
      *> (§1985:IX.4.9.4 GR14); random and dynamic access write in any
      *> order (§1985:IX.4.9.4 GR15). Any unexpected condition shows
      *> as a USE line or an *-INVALID / *-EOF-EARLY line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2409.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XS ASSIGN TO "g85bf2409s.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS XS-KEY
               FILE STATUS IS ST-S.
           SELECT XR ASSIGN TO "g85bf2409r.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS XR-KEY
               FILE STATUS IS ST-R.
           SELECT XV ASSIGN TO "g85bf2409v.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS XV-KEY
               FILE STATUS IS ST-V.
       DATA DIVISION.
       FILE SECTION.
       FD  XS.
       01  XS-REC.
           05 XS-KEY PIC X(4).
           05 XS-VAL PIC X(3).
       FD  XR.
       01  XR-REC.
           05 XR-KEY PIC X(4).
           05 XR-VAL PIC X(3).
       FD  XV.
       01  XV-REC.
           05 XV-KEY PIC X(4).
           05 XV-VAL PIC X(3).
       WORKING-STORAGE SECTION.
       01  ST-S PIC XX.
       01  ST-R PIC XX.
       01  ST-V PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON XS XR XV.
       ERR-PARA.
           DISPLAY "USE " ST-S " " ST-R " " ST-V.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       SEQ-PARA.
           OPEN OUTPUT XS.
           MOVE "K001V01" TO XS-REC.
           WRITE XS-REC INVALID KEY DISPLAY "S-W1-INVALID".
           DISPLAY "S-O-WRITE=" ST-S.
           MOVE "K002V02" TO XS-REC.
           WRITE XS-REC INVALID KEY DISPLAY "S-W2-INVALID".
           DISPLAY "S-O-WRITE=" ST-S.
           CLOSE XS.
           OPEN EXTEND XS.
           MOVE "K003V03" TO XS-REC.
           WRITE XS-REC INVALID KEY DISPLAY "S-W3-INVALID".
           DISPLAY "S-E-WRITE=" ST-S.
           CLOSE XS.
           OPEN INPUT XS.
           READ XS AT END DISPLAY "S-EOF-EARLY".
           DISPLAY "S-I-READ=" ST-S " " XS-REC.
           MOVE "K003" TO XS-KEY.
           START XS KEY IS EQUAL TO XS-KEY
               INVALID KEY DISPLAY "S-ST1-INVALID".
           DISPLAY "S-I-START=" ST-S.
           READ XS AT END DISPLAY "S-EOF-EARLY".
           DISPLAY "S-I-READ=" ST-S " " XS-REC.
           CLOSE XS.
           OPEN I-O XS.
           READ XS AT END DISPLAY "S-EOF-EARLY".
           DISPLAY "S-IO-READ=" ST-S " " XS-REC.
           MOVE "W01" TO XS-VAL.
           REWRITE XS-REC INVALID KEY DISPLAY "S-RW-INVALID".
           DISPLAY "S-IO-REWRITE=" ST-S.
           READ XS AT END DISPLAY "S-EOF-EARLY".
           DISPLAY "S-IO-READ=" ST-S " " XS-REC.
           DELETE XS RECORD.
           DISPLAY "S-IO-DELETE=" ST-S.
           MOVE "K003" TO XS-KEY.
           START XS KEY IS EQUAL TO XS-KEY
               INVALID KEY DISPLAY "S-ST2-INVALID".
           DISPLAY "S-IO-START=" ST-S.
           READ XS AT END DISPLAY "S-EOF-EARLY".
           DISPLAY "S-IO-READ=" ST-S " " XS-REC.
           CLOSE XS.
           OPEN INPUT XS.
           READ XS AT END DISPLAY "S-EOF-EARLY".
           DISPLAY "S-FINAL=" XS-REC.
           READ XS AT END DISPLAY "S-EOF-EARLY".
           DISPLAY "S-FINAL=" XS-REC.
           READ XS AT END DISPLAY "S-EOF".
           CLOSE XS.
       RAN-PARA.
           OPEN OUTPUT XR.
           MOVE "K002V02" TO XR-REC.
           WRITE XR-REC INVALID KEY DISPLAY "R-W1-INVALID".
           DISPLAY "R-O-WRITE=" ST-R.
           MOVE "K001V01" TO XR-REC.
           WRITE XR-REC INVALID KEY DISPLAY "R-W2-INVALID".
           DISPLAY "R-O-WRITE=" ST-R.
           CLOSE XR.
           OPEN INPUT XR.
           MOVE "K002" TO XR-KEY.
           READ XR INVALID KEY DISPLAY "R-R1-INVALID".
           DISPLAY "R-I-READ=" ST-R " " XR-REC.
           CLOSE XR.
           OPEN I-O XR.
           MOVE "K001" TO XR-KEY.
           READ XR INVALID KEY DISPLAY "R-R2-INVALID".
           DISPLAY "R-IO-READ=" ST-R " " XR-REC.
           MOVE "W01" TO XR-VAL.
           REWRITE XR-REC INVALID KEY DISPLAY "R-RW-INVALID".
           DISPLAY "R-IO-REWRITE=" ST-R.
           MOVE "K003V03" TO XR-REC.
           WRITE XR-REC INVALID KEY DISPLAY "R-W3-INVALID".
           DISPLAY "R-IO-WRITE=" ST-R.
           MOVE "K002" TO XR-KEY.
           DELETE XR RECORD INVALID KEY DISPLAY "R-D-INVALID".
           DISPLAY "R-IO-DELETE=" ST-R.
           CLOSE XR.
           OPEN INPUT XR.
           MOVE "K001" TO XR-KEY.
           READ XR INVALID KEY DISPLAY "R-K001-ABSENT".
           DISPLAY "R-FINAL=" XR-REC.
           MOVE "K002" TO XR-KEY.
           READ XR INVALID KEY DISPLAY "R-K002-ABSENT".
           MOVE "K003" TO XR-KEY.
           READ XR INVALID KEY DISPLAY "R-K003-ABSENT".
           DISPLAY "R-FINAL=" XR-REC.
           CLOSE XR.
       DYN-PARA.
           OPEN OUTPUT XV.
           MOVE "K002V02" TO XV-REC.
           WRITE XV-REC INVALID KEY DISPLAY "V-W1-INVALID".
           DISPLAY "V-O-WRITE=" ST-V.
           MOVE "K001V01" TO XV-REC.
           WRITE XV-REC INVALID KEY DISPLAY "V-W2-INVALID".
           DISPLAY "V-O-WRITE=" ST-V.
           CLOSE XV.
           OPEN INPUT XV.
           READ XV NEXT RECORD AT END DISPLAY "V-EOF-EARLY".
           DISPLAY "V-I-READ=" ST-V " " XV-REC.
           MOVE "K002" TO XV-KEY.
           READ XV INVALID KEY DISPLAY "V-R1-INVALID".
           DISPLAY "V-I-READ=" ST-V " " XV-REC.
           MOVE "K001" TO XV-KEY.
           START XV KEY IS EQUAL TO XV-KEY
               INVALID KEY DISPLAY "V-ST1-INVALID".
           DISPLAY "V-I-START=" ST-V.
           READ XV NEXT RECORD AT END DISPLAY "V-EOF-EARLY".
           DISPLAY "V-I-READ=" ST-V " " XV-REC.
           CLOSE XV.
           OPEN I-O XV.
           MOVE "K002" TO XV-KEY.
           READ XV INVALID KEY DISPLAY "V-R2-INVALID".
           DISPLAY "V-IO-READ=" ST-V " " XV-REC.
           MOVE "W02" TO XV-VAL.
           REWRITE XV-REC INVALID KEY DISPLAY "V-RW-INVALID".
           DISPLAY "V-IO-REWRITE=" ST-V.
           MOVE "K003V03" TO XV-REC.
           WRITE XV-REC INVALID KEY DISPLAY "V-W3-INVALID".
           DISPLAY "V-IO-WRITE=" ST-V.
           MOVE "K001" TO XV-KEY.
           START XV KEY IS EQUAL TO XV-KEY
               INVALID KEY DISPLAY "V-ST2-INVALID".
           DISPLAY "V-IO-START=" ST-V.
           READ XV NEXT RECORD AT END DISPLAY "V-EOF-EARLY".
           DISPLAY "V-IO-READ=" ST-V " " XV-REC.
           DELETE XV RECORD INVALID KEY DISPLAY "V-D-INVALID".
           DISPLAY "V-IO-DELETE=" ST-V.
           CLOSE XV.
           OPEN INPUT XV.
           READ XV NEXT RECORD AT END DISPLAY "V-EOF-EARLY".
           DISPLAY "V-FINAL=" XV-REC.
           READ XV NEXT RECORD AT END DISPLAY "V-EOF-EARLY".
           DISPLAY "V-FINAL=" XV-REC.
           READ XV NEXT RECORD AT END DISPLAY "V-EOF".
           CLOSE XV.
           EXIT PROGRAM.
       END PROGRAM G85BF2409.
      *>--- test
      *> id: 1985-GR-IX_4_4_4-5
      *> rules: [1985-GR-IX.4.4.4-5]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:IX.4.4.4 GR5 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPENTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO IXDATA
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IX-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-FILE
           LABEL RECORDS ARE STANDARD.
       01  IX-REC.
           05  IX-KEY  PIC X(4).
           05  IX-DATA PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON IX-FILE.
       ERR-PARA.
           DISPLAY "USE " WS-STAT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT IX-FILE.
           MOVE "K001" TO IX-KEY.
           MOVE "ALPHA" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE IX-FILE.
           OPEN INPUT IX-FILE.
           READ IX-FILE AT END DISPLAY "NO RECORD".
           DISPLAY "INPUT " IX-DATA.
           CLOSE IX-FILE.
           OPEN I-O IX-FILE.
           READ IX-FILE AT END DISPLAY "NO RECORD".
           DISPLAY "I-O " IX-DATA.
           MOVE "OMEGA" TO IX-DATA.
           REWRITE IX-REC INVALID KEY DISPLAY "REWRITE FAILED".
           CLOSE IX-FILE.
           OPEN EXTEND IX-FILE.
           MOVE "K002" TO IX-KEY.
           MOVE "DELTA" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "EXTEND FAILED".
           CLOSE IX-FILE.
           OPEN INPUT IX-FILE.
           READ IX-FILE AT END DISPLAY "NO RECORD".
           DISPLAY "FINAL " IX-DATA.
           READ IX-FILE AT END DISPLAY "NO RECORD".
           DISPLAY "FINAL " IX-DATA.
           OPEN INPUT IX-FILE.
           EXIT PROGRAM.
       END PROGRAM OPENTST.
      *>--- test
      *> id: 1985-GR-IX_4_4_4-5-use-85
      *> rules: [1985-GR-IX.4.4.4-5]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:IX.4.4.4 GR5: "Following the initial execution of an
      *> OPEN statement for a file, each subsequent OPEN statement
      *> execution for that same file must be preceded by the execution
      *> of a CLOSE statement" The file is opened INPUT, I-O, EXTEND
      *> and INPUT again, each time after a CLOSE; an OPEN with no
      *> CLOSE before it ends with status 41 (§1985:IX.1.3.4 GRL2.5a).
      *> A use-ends-run test (kb/Work PB6888): the one critical status
      *> is shown inside the USE procedure, which ends the run unit
      *> with STOP RUN, so what the implementor does after a critical
      *> status (§1985:IX.1.3.4) decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688814.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO IXDATA
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IX-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-FILE
           LABEL RECORDS ARE STANDARD.
       01  IX-REC.
           05  IX-KEY  PIC X(4).
           05  IX-DATA PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON IX-FILE.
       ERR-PARA.
           DISPLAY "USE " WS-STAT.
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT IX-FILE.
           MOVE "K001" TO IX-KEY.
           MOVE "ALPHA" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE IX-FILE.
           OPEN INPUT IX-FILE.
           READ IX-FILE AT END DISPLAY "NO RECORD".
           DISPLAY "INPUT " IX-DATA.
           CLOSE IX-FILE.
           OPEN I-O IX-FILE.
           READ IX-FILE AT END DISPLAY "NO RECORD".
           DISPLAY "I-O " IX-DATA.
           MOVE "OMEGA" TO IX-DATA.
           REWRITE IX-REC INVALID KEY DISPLAY "REWRITE FAILED".
           CLOSE IX-FILE.
           OPEN EXTEND IX-FILE.
           MOVE "K002" TO IX-KEY.
           MOVE "DELTA" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "EXTEND FAILED".
           CLOSE IX-FILE.
           OPEN INPUT IX-FILE.
           READ IX-FILE AT END DISPLAY "NO RECORD".
           DISPLAY "FINAL " IX-DATA.
           READ IX-FILE AT END DISPLAY "NO RECORD".
           DISPLAY "FINAL " IX-DATA.
           OPEN INPUT IX-FILE.
           STOP RUN.
      *>--- test
      *> id: 1985-GR-IX_4_4_4-7
      *> rules: [1985-GR-IX.4.4.4-7]
      *> accept: [85]
      *>---
      *> §1985:IX.4.4.4 GR7 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LABTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO IXFILE
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-FILE
           LABEL RECORDS ARE STANDARD.
       01  IX-REC.
           05 IX-KEY  PIC X(4).
           05 IX-DATA PIC X(9).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IX-FILE.
           MOVE "0001" TO IX-KEY.
           MOVE "LABELS OK" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE IX-FILE.
           OPEN INPUT IX-FILE.
           READ IX-FILE AT END MOVE "EOF" TO IX-DATA.
           DISPLAY IX-DATA.
           CLOSE IX-FILE.
           EXIT PROGRAM.
       END PROGRAM LABTST.
      *>--- test
      *> id: g85_bf23_04
      *> rules: [1985-SR-IX.4.4.3-2]
      *> accept: [85]
      *>---
      *> §1985:IX.4.4.3 SR2 - "The files referenced in the OPEN statement need not
      *> all have the same organization or access." (Indexed I-O module)
      * A PERMISSIVE rule: the compiler must accept, and run, ONE OPEN
      * statement naming files of three organizations and three access
      * modes: FQ SEQUENTIAL/ACCESS SEQUENTIAL, FR RELATIVE/ACCESS
      * DYNAMIC, FX INDEXED/ACCESS SEQUENTIAL. It is written once with
      * OUTPUT and once with INPUT.
      * DERIVATION (each citation run through scripts/spec/cite.py):
      *  - The rule makes the mixed list legal, so the program compiles
      *    at 85 (a refusal is the failure of this leg).
      *  - §1985:IX.4.4.4 GR17: the result "is the same as if a separate OPEN
      *    statement had been written for each file-name", so each file
      *    gets its own I-O status; OUTPUT creates each file, INPUT
      *    opens it, and every OPEN and CLOSE succeeds: 00 on every
      *    status line (§1985:IX.1.3.4 "The input-output statement is
      *    successfully executed and no further information is
      *    available").
      *  - The record read back from each file is the one written to
      *    that file, so each file connector was associated with its
      *    own file: QREC=QQQQQQ, RREC=RRRRRR, XREC=X01XXX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2304.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FQ ASSIGN TO "g85bf2304q.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST-Q.
           SELECT FR ASSIGN TO "g85bf2304r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK
               FILE STATUS IS ST-R.
           SELECT FX ASSIGN TO "g85bf2304x.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS X-KEY
               FILE STATUS IS ST-X.
       DATA DIVISION.
       FILE SECTION.
       FD  FQ.
       01  Q-REC PIC X(6).
       FD  FR.
       01  R-REC PIC X(6).
       FD  FX.
       01  X-REC.
           05 X-KEY PIC X(3).
           05 X-VAL PIC X(3).
       WORKING-STORAGE SECTION.
       01  RK   PIC 9(4).
       01  ST-Q PIC XX.
       01  ST-R PIC XX.
       01  ST-X PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FQ FR FX.
           DISPLAY "OUTQ=" ST-Q.
           DISPLAY "OUTR=" ST-R.
           DISPLAY "OUTX=" ST-X.
           MOVE "QQQQQQ" TO Q-REC.
           WRITE Q-REC.
           MOVE 1 TO RK.
           MOVE "RRRRRR" TO R-REC.
           WRITE R-REC INVALID KEY DISPLAY "RWINV".
           MOVE "X01" TO X-KEY.
           MOVE "XXX" TO X-VAL.
           WRITE X-REC INVALID KEY DISPLAY "XWINV".
           CLOSE FQ FR FX.
           DISPLAY "CLSQ=" ST-Q.
           DISPLAY "CLSR=" ST-R.
           DISPLAY "CLSX=" ST-X.
           MOVE SPACES TO Q-REC R-REC X-REC.
           OPEN INPUT FQ FR FX.
           DISPLAY "INQ=" ST-Q.
           DISPLAY "INR=" ST-R.
           DISPLAY "INX=" ST-X.
           READ FQ AT END DISPLAY "QEOF".
           DISPLAY "QREC=" Q-REC.
           MOVE 1 TO RK.
           READ FR INVALID KEY DISPLAY "RINV".
           DISPLAY "RREC=" R-REC.
           READ FX AT END DISPLAY "XEOF".
           DISPLAY "XREC=" X-REC.
           CLOSE FQ FR FX.
           EXIT PROGRAM.
       END PROGRAM G85BF2304.
