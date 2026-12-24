      *>--- conformance-case
      *> id: SR-14_9_24_3-13
      *> rules: [SR-14.9.24.3-13]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.24.3 SR13: "If file-name-2 or file-name-3 references a
      *> relative or an indexed file, its access mode shall be sequential or
      *> dynamic." RA is a relative file in sequential access, RB one in
      *> dynamic access, IC an indexed file in dynamic access and ID1 one in
      *> sequential access.
      *> Fails if the compiler refuses one of the four, or if one of them is
      *> not read from its first record to its last.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGREL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RA ASSIGN TO "MRGRA.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
           SELECT RB ASSIGN TO "MRGRB.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-RK.
           SELECT IC ASSIGN TO "MRGIC.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IC-REC.
           SELECT ID1 ASSIGN TO "MRGID.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS ID-REC.
           SELECT MF ASSIGN TO "MRGMF.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD RA.
       01 RA-REC PIC X(2).
       FD RB.
       01 RB-REC PIC X(2).
       FD IC.
       01 IC-REC PIC X(2).
       FD ID1.
       01 ID-REC PIC X(2).
       SD MF.
       01 MF-REC.
          05 MF-KEY PIC X(2).
       WORKING-STORAGE SECTION.
       01 WS-RK PIC 9(4).
       01 WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RA
           MOVE "A1" TO RA-REC
           WRITE RA-REC
           MOVE "C1" TO RA-REC
           WRITE RA-REC
           MOVE "E1" TO RA-REC
           WRITE RA-REC
           CLOSE RA
           OPEN OUTPUT RB
           MOVE 1 TO WS-RK
           MOVE "B2" TO RB-REC
           WRITE RB-REC
           MOVE 2 TO WS-RK
           MOVE "D2" TO RB-REC
           WRITE RB-REC
           MOVE 3 TO WS-RK
           MOVE "F2" TO RB-REC
           WRITE RB-REC
           CLOSE RB
           OPEN OUTPUT IC ID1
           MOVE "A3" TO IC-REC
           WRITE IC-REC
           MOVE "F3" TO IC-REC
           WRITE IC-REC
           MOVE "B4" TO ID-REC
           WRITE ID-REC
           MOVE "E4" TO ID-REC
           WRITE ID-REC
           CLOSE IC ID1
           MERGE MF ON ASCENDING KEY MF-KEY
               USING RA RB IC ID1
               OUTPUT PROCEDURE IS OUT-P
           STOP RUN.
       OUT-P.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN MF
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY MF-REC
               END-RETURN
           END-PERFORM.
