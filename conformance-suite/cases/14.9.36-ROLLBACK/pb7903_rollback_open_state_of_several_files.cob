*>--- conformance-case
*> id: pb7903_rollback_open_state_of_several_files
*> rules: [GR-14.9.36.4-3, GR-9.1.15-p8, GR-14.9.36.4-4,
*>    GR-14.9.36.4-6]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3, A.4.7]
*> source-format: free
*>---
*> kb/Work PB7903 - which files a ROLLBACK opens and closes (ISO 14.9.36.4 GR3, "All files and data-items referenced in active
*> APPLY COMMIT clauses are restored to the state they were in at the execution of the last COMMIT statement"; ISO 9.1.15).
*> Each second connector (suffix 2) is SHARING WITH NO OTHER and no clause names it: 61 while the first is open, 00 when its
*> file lock is released (ISO 9.1.13.9 item 1).
*> Leg 1: E is EXTERNAL and the APPLY COMMIT clauses of both programs name it: one file connector (ISO 12.4.6.3.4 GR2). Main
*>   opens E before the COMMIT; PB7903N closes it after; the ROLLBACK in main opens it again. PB7903N's own file N, opened since
*>   the COMMIT and left open there, is closed, though main executes the ROLLBACK. U, which no clause names, was opened since and
*>   stays open: a READ delivers its record.
*> Leg 2: N is open at the COMMIT and PB7903N is canceled after it. The CANCEL closes N and its file connector ceases to exist
*>   with the program (ISO 14.9.5.4 GR3, GR9), so the ROLLBACK has no N to open: N2's OPEN is 00. E, whose connector is the run unit's, is
*>   open again.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7903M.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT E ASSIGN TO "pb7903e.dat"
               SHARING WITH ALL OTHER FILE STATUS IS SE.
           SELECT E2 ASSIGN TO "pb7903e.dat"
               SHARING WITH NO OTHER FILE STATUS IS S2.
           SELECT N2 ASSIGN TO "pb7903n.dat"
               SHARING WITH NO OTHER FILE STATUS IS S2.
           SELECT U ASSIGN TO "pb7903u.dat" FILE STATUS IS SU.
       I-O-CONTROL.
           APPLY COMMIT ON E.
       DATA DIVISION.
       FILE SECTION.
       FD E IS EXTERNAL.
       01 EREC PIC X(4).
       FD E2.
       01 E2REC PIC X(4).
       FD N2.
       01 N2REC PIC X(4).
       FD U.
       01 UREC PIC X(4).
       WORKING-STORAGE SECTION.
       01 SE PIC XX EXTERNAL.
       01 S2 PIC XX.
       01 SU PIC XX.
       01 REQ PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT U
           MOVE "UUUU" TO UREC
           WRITE UREC
           CLOSE U
           MOVE "CREATE" TO REQ
           CALL "PB7903N" USING REQ
           OPEN OUTPUT E
           MOVE "E001" TO EREC
           WRITE EREC
           CLOSE E
           OPEN INPUT E
           COMMIT
           MOVE "CLOSE-E" TO REQ
           CALL "PB7903N" USING REQ
           MOVE "OPEN-N" TO REQ
           CALL "PB7903N" USING REQ
           OPEN INPUT U
           PERFORM TRY-SECOND
           ROLLBACK
           DISPLAY "LEG 1"
           PERFORM TRY-SECOND
           READ E
           DISPLAY "E READ " EREC " " SE
           READ U
           DISPLAY "U READ " UREC " " SU
           CLOSE E
           OPEN INPUT E
           MOVE "OPEN-N" TO REQ
           CALL "PB7903N" USING REQ
           COMMIT
           CLOSE E
           CANCEL "PB7903N"
           ROLLBACK
           DISPLAY "LEG 2"
           PERFORM TRY-SECOND
           CLOSE E
           CLOSE U
           STOP RUN.
       TRY-SECOND.
           OPEN INPUT E2
           DISPLAY "E2 OPEN " S2
           IF S2 = "00" CLOSE E2 END-IF
           OPEN INPUT N2
           DISPLAY "N2 OPEN " S2
           IF S2 = "00" CLOSE N2 END-IF.
       END PROGRAM PB7903M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7903N.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT E ASSIGN TO "pb7903e.dat"
               SHARING WITH ALL OTHER FILE STATUS IS SE.
           SELECT N ASSIGN TO "pb7903n.dat"
               SHARING WITH ALL OTHER FILE STATUS IS SN.
       I-O-CONTROL.
           APPLY COMMIT ON E N.
       DATA DIVISION.
       FILE SECTION.
       FD E IS EXTERNAL.
       01 EREC PIC X(4).
       FD N.
       01 NREC PIC X(4).
       WORKING-STORAGE SECTION.
       01 SE PIC XX EXTERNAL.
       01 SN PIC XX.
       LINKAGE SECTION.
       01 REQUEST PIC X(8).
       PROCEDURE DIVISION USING REQUEST.
       MAIN-P.
           EVALUATE REQUEST
               WHEN "CREATE"
                   OPEN OUTPUT N
                   MOVE "N001" TO NREC
                   WRITE NREC
                   CLOSE N
               WHEN "CLOSE-E"
                   CLOSE E
               WHEN "OPEN-N"
                   OPEN INPUT N
                   DISPLAY "N OPEN " SN
           END-EVALUATE
           GOBACK.
       END PROGRAM PB7903N.
