      *>--- conformance-case
      *> id: 2002-GR-14_8_37_3-20
      *> rules: [2002-SR-14.8.37.2-1, 2002-GR-14.8.37.3-20,
      *>    2002-GR-14.8.37.3-21]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.37.2 SR1: "The access mode of the file referenced
      *> by file-name-1 shall be either sequential or dynamic." F is
      *> in sequential access, D in dynamic access. §2002:14.8.37.3
      *> GR20: with FIRST on a sequential file "the file position
      *> indicator is set to 1 if records exist in the physical
      *> file", so the next READ gives record 1 again; GR21: with
      *> LAST it is "set to the record number of the last existing
      *> logical record", so the next READ gives record 3. "If no
      *> records exist in the file", either sets '23' and the invalid
      *> key condition: E is empty.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRTSEQ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "strtseqf.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT E ASSIGN TO "strtseqe.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ES.
           SELECT D ASSIGN TO "strtseqd.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS DK
               FILE STATUS IS DS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-R PIC X(3).
       FD E.
       01 E-R PIC X(3).
       FD D.
       01 D-R PIC X(3).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 ES PIC XX.
       01 DS PIC XX.
       01 DK PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F E D
           WRITE F-R FROM "ONE"
           WRITE F-R FROM "TWO"
           WRITE F-R FROM "TRE"
           MOVE 1 TO DK
           WRITE D-R FROM "ONE"
           MOVE 2 TO DK
           WRITE D-R FROM "TWO"
           CLOSE F E D
           OPEN INPUT F E D
           READ F AT END DISPLAY "AT END" END-READ
           READ F AT END DISPLAY "AT END" END-READ
           DISPLAY "SECOND READ " F-R
           START F FIRST
               INVALID KEY DISPLAY "FIRST INVALID " FS
               NOT INVALID KEY DISPLAY "FIRST " FS
           END-START
           READ F AT END DISPLAY "AT END" END-READ
           DISPLAY "READ " F-R
           START F LAST
               INVALID KEY DISPLAY "LAST INVALID " FS
               NOT INVALID KEY DISPLAY "LAST " FS
           END-START
           READ F AT END DISPLAY "AT END" END-READ
           DISPLAY "READ " F-R
           READ F AT END DISPLAY "THEN AT END" END-READ
           START E FIRST
               INVALID KEY DISPLAY "EMPTY FIRST INVALID " ES
               NOT INVALID KEY DISPLAY "EMPTY FIRST " ES
           END-START
           START E LAST
               INVALID KEY DISPLAY "EMPTY LAST INVALID " ES
               NOT INVALID KEY DISPLAY "EMPTY LAST " ES
           END-START
           MOVE 2 TO DK
           START D KEY = DK
               INVALID KEY DISPLAY "DYNAMIC INVALID " DS
               NOT INVALID KEY DISPLAY "DYNAMIC " DS
           END-START
           READ D NEXT AT END DISPLAY "AT END" END-READ
           DISPLAY "READ " D-R
           CLOSE F E D
           STOP RUN.
