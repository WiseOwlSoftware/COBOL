*>--- conformance-case
*> id: pb981_fd_pointer_record
*> rules: [GR-13.18.33.4-3]
*> accept: [2002]
*> source-format: free
*> portable: unverified
*>---
      *> A level-1 POINTER record is legal in the file section: "A USAGE clause with the OBJECT REFERENCE, POINTER,
      *> or PROGRAM-POINTER phrase may be specified only for an elementary data item with level 1" (§2002:13.16.58.2
      *> SR13), and only OBJECT REFERENCE is barred from the file section (SR14). §2002:13.16.31.3 GR3: "Multiple
      *> level 1 entries subordinate to a CD, FD, or SD entry represent implicit redefinitions of the same area", so
      *> RP is a second description of F's record area. A data-pointer may be referenced explicitly in a SET statement
      *> or a relation condition but not in a WRITE (SR8), so the file is written through R2 alone and RP is only set
      *> and compared; its bytes are never read as R2, since their representation is the implementor's (GR15).
      *>   READ 1  R2 = 0123456789, the record written.
      *>   SET RP TO P2 stores the address of X in the record area, and RP = P2 compares equal: RP SAME.
      *>   READ 2  there is no second record: the AT END phrase runs, R2 EOF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB981PTR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb981ptr.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R2 PIC X(10).
       01 RP USAGE POINTER.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "WXYZ".
       01 P2 USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN.
           SET P2 TO ADDRESS OF X
           OPEN OUTPUT F
           MOVE "0123456789" TO R2
           WRITE R2
           CLOSE F
           OPEN INPUT F
           READ F
               AT END DISPLAY "R2 EOF"
           END-READ
           DISPLAY "R2=[" R2 "]"
           SET RP TO P2
           IF RP = P2
               DISPLAY "RP SAME"
           ELSE
               DISPLAY "RP CHANGED"
           END-IF
           READ F
               AT END DISPLAY "R2 EOF"
           END-READ
           CLOSE F
           STOP RUN.
