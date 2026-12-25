*>--- conformance-case
*> id: GR-14_9_36_4-3
*> rules: [GR-14.9.36.4-3, GR-9.1.18.4-p1, DOC-A.4.3-5, SR-14.9.27.3-8]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3, A.4.7]
*> source-format: free
*>---
*> ISO 14.9.36.4 GR3: "All files and data-items referenced in active APPLY COMMIT clauses are restored to the state they
*> were in at the execution of the last COMMIT statement ... This includes the setting of all file and record locks on
*> those files." (cite.py: OK 14.9.36.4 3))
*> A is open INPUT at the COMMIT and closed after it. The ROLLBACK opens it again with its file lock, so B, a second
*> connector for the file with SHARING WITH NO OTHER, answers 61 (9.1.13.9) and READ A delivers the record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RBOPEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT A ASSIGN TO "rbopen.dat" ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER FILE STATUS IS SA.
           SELECT B ASSIGN TO "rbopen.dat" ORGANIZATION IS SEQUENTIAL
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
           OPEN INPUT A
           COMMIT
           CLOSE A
           ROLLBACK
           OPEN INPUT B
           DISPLAY "B-OPEN " SB
           READ A
               AT END DISPLAY "END"
               NOT AT END DISPLAY "GOT " AR
           END-READ
           STOP RUN.
