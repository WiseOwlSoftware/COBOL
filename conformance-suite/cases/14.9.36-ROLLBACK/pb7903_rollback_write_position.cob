*>--- conformance-case
*> id: pb7903_rollback_write_position
*> rules: [GR-14.9.36.4-3, GR-14.9.51.4-29, GR-14.9.51.4-38]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3]
*> source-format: free
*>---
*> kb/Work PB7903 - where the next WRITE goes through a connector that stays open across a ROLLBACK. ISO 14.9.36.4 GR3 restores
*> the file to its state at the last COMMIT, so the records released since are gone and count for nothing:
*> R, relative, sequential access, open OUTPUT: records 1 and 2 are committed, 3 and 4 rolled back. ISO 14.9.51.4 GR29 a) numbers
*>   the released records in ascending order, so the next one is 3, moved into the relative key item.
*> X, indexed, sequential access, open OUTPUT: key 10 is committed, key 30 rolled back. ISO 14.9.51.4 GR38 requires ascending prime
*>   record key values, and 20 follows 10: 00, not 21.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7903W.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT R ASSIGN TO "pb7903wr.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RK FILE STATUS IS SR.
           SELECT X ASSIGN TO "pb7903wx.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS XK FILE STATUS IS SX.
       I-O-CONTROL.
           APPLY COMMIT ON R X.
       DATA DIVISION.
       FILE SECTION.
       FD R.
       01 RREC PIC X(4).
       FD X.
       01 XREC.
          05 XK PIC XX.
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 RK-E PIC Z(3)9.
       01 SR PIC XX.
       01 SX PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT R
           MOVE "R001" TO RREC
           WRITE RREC
           MOVE "R002" TO RREC
           WRITE RREC
           OPEN OUTPUT X
           MOVE "10" TO XK
           WRITE XREC
           COMMIT
           MOVE "R003" TO RREC
           WRITE RREC
           MOVE "R004" TO RREC
           WRITE RREC
           MOVE RK TO RK-E
           DISPLAY "R RECORD " RK-E
           MOVE "30" TO XK
           WRITE XREC
           DISPLAY "X KEY " XK " " SX
           ROLLBACK
           MOVE "R03B" TO RREC
           WRITE RREC
           MOVE RK TO RK-E
           DISPLAY "R RECORD " RK-E " " SR
           MOVE "20" TO XK
           WRITE XREC
               INVALID KEY DISPLAY "INVALID KEY " SX
           END-WRITE
           DISPLAY "X KEY " XK " " SX
           CLOSE R
           CLOSE X
           STOP RUN.
