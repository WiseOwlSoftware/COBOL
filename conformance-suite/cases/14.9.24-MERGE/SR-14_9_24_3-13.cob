      *>--- conformance-case
      *> id: SR-14_9_24_3-13
      *> rules: [SR-14.9.24.3-13]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.24.3 SR13 (MERGE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGREL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RA ASSIGN TO "MRGRA.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
           SELECT RB ASSIGN TO "MRGRB.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-RK.
           SELECT MF ASSIGN TO "MRGMF.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD RA.
       01 RA-REC PIC X(2).
       FD RB.
       01 RB-REC PIC X(2).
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
           MERGE MF ON ASCENDING KEY MF-KEY
               USING RA RB
               OUTPUT PROCEDURE IS OUT-P
           STOP RUN.
       OUT-P.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN MF
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY MF-REC
               END-RETURN
           END-PERFORM.
