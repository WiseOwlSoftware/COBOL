      *>--- conformance-case
      *> id: pb7032_indexed_sequential_statements_85
      *> rules: [1985-SR-IX.4.3.3-1, 1985-SR-IX.4.4.3-1,
      *>    1985-GR-IX.4.4.4-8, 1985-GR-IX.4.4.4-9,
      *>    1985-GR-IX.4.4.4-16, 1985-SR-IX.4.5.3-1,
      *>    1985-SR-IX.4.5.3-5, 1985-SR-IX.4.6.3-1,
      *>    1985-SR-IX.4.9.3-1, 1985-GR-IX.4.9.4-2,
      *>    1985-GR-IX.1.3.4-L2.2, 1985-FMT-IX.2.3.2,
      *>    1985-GR-IX.4.5.4-10, 1985-GR-IX.4.5.4-4,
      *>    1985-GR-IX.4.5.4-7, 1985-GR-IX.4.4.4-1,
      *>    1985-SR-IX.4.3.3-2]
      *> accept: [85]
      *> requires: [A.3-31, A.3-32, A.3-34, A.3-35, intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.4.3 SR1 (the EXTEND phrase only for a file in the
      *> sequential access mode) and the statements of an indexed file
      *> in that mode. OPEN EXTEND takes records whose prime key is
      *> above the highest in the file (§1985:IX.4.9.4 GR14). In the
      *> sequential access mode REWRITE keeps the prime key of the
      *> record last read (§1985:IX.4.6.4 GR13; its INVALID KEY phrase is
      *> required, §1985:IX.4.6.3 SR3) and DELETE names no
      *> INVALID KEY phrase (§1985:IX.4.3.3 SR1): the record deleted
      *> is skipped by the next READ. READ INTO and WRITE FROM, the
      *> latter with an alphanumeric function as the source
      *> (§1985:IX.4.9.3 SR1), use a storage area other than the
      *> record's. Each OPEN of a file as the program describes it is
      *> successful with status 00 (§1985:IX.4.4.4 GR16,
      *> §1985:IX.1.3.4 GR1: nothing conflicts). An OPTIONAL file
      *> that is not present, opened INPUT, gives 05
      *> (§1985:IX.1.3.4 GR1); the file position indicator then shows
      *> an optional input file not present (§1985:IX.4.4.4 GR9), so a
      *> sequential READ is the at end condition, status 10
      *> (§1985:IX.1.3.4 GR2). A random READ or a START of a record
      *> that is absent is the invalid key condition, status 23
      *> (§1985:IX.1.3.4 GR3). Under
      *> SAME RECORD AREA a record written through one file is also a
      *> record of the other file (§1985:IX.4.9.4 GR2). Each leg fails
      *> if a record, a status or an order is wrong.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7032I05.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SX ASSIGN TO "PB7032I5S"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS S-KEY
               FILE STATUS IS WS-ST.
           SELECT OPTIONAL OX ASSIGN TO "PB7032I5OPT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS O-KEY
               FILE STATUS IS WS-OS.
           SELECT W1 ASSIGN TO "PB7032I5W1"
               ORGANIZATION IS INDEXED
               RECORD KEY IS W1-KEY.
           SELECT W2 ASSIGN TO "PB7032I5W2"
               ORGANIZATION IS INDEXED
               RECORD KEY IS W2-KEY.
       I-O-CONTROL.
           SAME RECORD AREA FOR W1 W2.
       DATA DIVISION.
       FILE SECTION.
       FD  SX.
       01  S-REC.
           05  S-KEY        PIC X(2).
           05  S-DATA       PIC X(4).
       FD  OX.
       01  O-REC.
           05  O-KEY        PIC X(2).
           05  O-DATA       PIC X(4).
       FD  W1.
       01  W1-REC.
           05  W1-KEY       PIC X(2).
           05  W1-DATA      PIC X(4).
       FD  W2.
       01  W2-REC.
           05  W2-KEY       PIC X(2).
           05  W2-DATA      PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-ST            PIC XX.
       01  WS-OS            PIC XX.
       01  WS-IN            PIC X(6).
       01  WS-OUT           PIC X(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SX.
           DISPLAY "OPEN OUT " WS-ST.
           MOVE "A1ONE1" TO WS-IN.
           WRITE S-REC FROM WS-IN
               INVALID KEY DISPLAY "W1 INVALID " WS-ST.
           WRITE S-REC FROM FUNCTION UPPER-CASE("b2two2")
               INVALID KEY DISPLAY "W2 INVALID " WS-ST.
           CLOSE SX.
           OPEN EXTEND SX.
           DISPLAY "OPEN EXT " WS-ST.
           MOVE "C3THR3" TO WS-IN.
           WRITE S-REC FROM WS-IN
               INVALID KEY DISPLAY "W3 INVALID " WS-ST.
           CLOSE SX.
           OPEN I-O SX.
           DISPLAY "OPEN IO " WS-ST.
           READ SX RECORD INTO WS-OUT
               AT END DISPLAY "EARLY END".
           DISPLAY "R1 " WS-OUT.
           MOVE "A1NEW1" TO WS-IN.
           REWRITE S-REC FROM WS-IN
               INVALID KEY DISPLAY "RW INVALID " WS-ST.
           DISPLAY "REWRITE " WS-ST.
           READ SX NEXT RECORD INTO WS-OUT
               AT END DISPLAY "EARLY END".
           DISPLAY "R2 " WS-OUT.
           DELETE SX RECORD.
           DISPLAY "DELETE " WS-ST.
           READ SX INTO WS-OUT
               AT END DISPLAY "EARLY END".
           DISPLAY "R3 " WS-OUT.
           READ SX
               AT END DISPLAY "END " WS-ST.
           CLOSE SX.
           OPEN INPUT SX.
           DISPLAY "OPEN IN " WS-ST.
           READ SX INTO WS-OUT
               AT END DISPLAY "EARLY END".
           DISPLAY "I1 " WS-OUT.
           READ SX INTO WS-OUT
               AT END DISPLAY "EARLY END".
           DISPLAY "I2 " WS-OUT.
           READ SX
               AT END DISPLAY "I END " WS-ST.
           CLOSE SX.
           OPEN INPUT OX.
           DISPLAY "OPT OPEN " WS-OS.
           READ OX NEXT RECORD
               AT END DISPLAY "OPT NEXT " WS-OS.
           MOVE "K1" TO O-KEY.
           READ OX
               INVALID KEY DISPLAY "OPT RANDOM " WS-OS.
           START OX KEY IS EQUAL TO O-KEY
               INVALID KEY DISPLAY "OPT START " WS-OS.
           CLOSE OX.
           OPEN OUTPUT W1.
           OPEN OUTPUT W2.
           MOVE "AA1111" TO W1-REC.
           WRITE W1-REC
               INVALID KEY DISPLAY "SAME INVALID".
           DISPLAY "SAME W2 " W2-REC.
           CLOSE W1 LOCK W2 LOCK.
           STOP RUN.
