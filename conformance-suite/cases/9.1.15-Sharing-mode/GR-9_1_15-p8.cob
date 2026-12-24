*>--- conformance-case
*> id: GR-9_1_15-p8
*> rules: [GR-9.1.15-p8, GR-14.9.36.4-3, GR-14.9.7.4-4, GR-14.9.6.4-9]
*> accept: {from: 2023}
*> requires: [A.3-6, A.3-32, A.3-34, A.4.3, A.4.7]
*> source-format: free
*>---
*> ISO 9.1.15, of a file subject to commit and rollback: "the file lock is removed by the COMMIT statement" when it was
*> closed, and "In the case of a file subject to commit and rollback, where a file was not open prior to the previous commit
*> or if none the start of the run unit and was subsequently opened, the file lock is released by the ROLLBACK statement."
*> (cite.py: OK 9.1.15)
*> B is a second connector for A's file with SHARING WITH NO OTHER: its OPEN is 61 (9.1.13.9) while A's file lock stands.
*> CLOSED-UNCOMMITTED: A is closed and its lock kept until the COMMIT (14.9.6.4 GR9). CLOSED-ROLLBACK: opened and closed
*> since the COMMIT. A-OPEN: A is open. OPEN-ROLLBACK: opened since the COMMIT and still open at the ROLLBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RBLOCK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT A ASSIGN TO "rblock.dat" ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER FILE STATUS IS SA.
           SELECT B ASSIGN TO "rblock.dat" ORGANIZATION IS SEQUENTIAL
               SHARING WITH NO OTHER FILE STATUS IS SB.
       I-O-CONTROL.
           APPLY COMMIT ON A.
       DATA DIVISION.
       FILE SECTION.
       FD A.
       01 AR PIC X(2).
       FD B.
       01 BR PIC X(2).
       WORKING-STORAGE SECTION.
       01 SA PIC XX.
       01 SB PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT A
           MOVE "C1" TO AR
           WRITE AR
           CLOSE A
           OPEN INPUT B
           DISPLAY "CLOSED-UNCOMMITTED " SB
           COMMIT
           OPEN INPUT B
           DISPLAY "AFTER-COMMIT " SB
           CLOSE B
           OPEN EXTEND A
           MOVE "X1" TO AR
           WRITE AR
           CLOSE A
           ROLLBACK
           OPEN INPUT B
           DISPLAY "CLOSED-ROLLBACK " SB
           CLOSE B
           OPEN INPUT A
           OPEN INPUT B
           DISPLAY "A-OPEN " SB
           ROLLBACK
           OPEN INPUT B
           DISPLAY "OPEN-ROLLBACK " SB
           STOP RUN.
