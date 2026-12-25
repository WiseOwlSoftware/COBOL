      *>--- conformance-case
      *> id: record_key_name_is_local
      *> rules: [2002-GR-8.4.5.1.3-p1, 2014-GR-8.4.5.1.3-p1]
      *> accept: [2002, 2014]
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> §2002:8.4.5.1.3 and §2014:8.4.5.1.3: the record-key-name of
      *> a SOURCE phrase "is global if the GLOBAL clause is specified
      *> in the file description entry for that file; otherwise, the
      *> record-key-name is local."
      *> Neither FD has the GLOBAL clause, so each program has its
      *> own SKEY: KA then KB in the outer one, KB then KA in the
      *> contained one. The READ by SKEY finds the record MMMM in
      *> both files, and the READ NEXT gives the record that follows
      *> it in the order of that key: ZZAA (THREE) in the outer
      *> program, and AAZZ (ONE), whose key is ZZAA, in the contained
      *> one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RKLOUT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT KF ASSIGN TO "RKLOUT.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS KP
               ALTERNATE RECORD KEY IS SKEY SOURCE IS KA KB.
       DATA DIVISION.
       FILE SECTION.
       FD KF.
       01 KR.
          05 KP PIC X.
          05 KA PIC X(2).
          05 KB PIC X(2).
          05 KD PIC X(5).
       PROCEDURE DIVISION.
       M-P.
           OPEN OUTPUT KF
           MOVE "1AAZZONE  " TO KR
           WRITE KR
           MOVE "2MMMMTWO  " TO KR
           WRITE KR
           MOVE "3ZZAATHREE" TO KR
           WRITE KR
           CLOSE KF
           OPEN INPUT KF
           CALL "RKLINN"
           MOVE "MM" TO KA KB
           READ KF KEY IS SKEY
               INVALID KEY DISPLAY "NO RECORD"
           END-READ
           READ KF NEXT RECORD
               AT END DISPLAY "NO NEXT RECORD"
           END-READ
           DISPLAY "OUTER " KD
           CLOSE KF
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RKLINN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT KF ASSIGN TO "RKLINN.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS KP
               ALTERNATE RECORD KEY IS SKEY SOURCE IS KB KA.
       DATA DIVISION.
       FILE SECTION.
       FD KF.
       01 KR.
          05 KP PIC X.
          05 KA PIC X(2).
          05 KB PIC X(2).
          05 KD PIC X(5).
       PROCEDURE DIVISION.
       M-P.
           OPEN OUTPUT KF
           MOVE "1AAZZONE  " TO KR
           WRITE KR
           MOVE "2MMMMTWO  " TO KR
           WRITE KR
           MOVE "3ZZAATHREE" TO KR
           WRITE KR
           CLOSE KF
           OPEN INPUT KF
           MOVE "MM" TO KA KB
           READ KF KEY IS SKEY
               INVALID KEY DISPLAY "NO RECORD"
           END-READ
           READ KF NEXT RECORD
               AT END DISPLAY "NO NEXT RECORD"
           END-READ
           DISPLAY "INNER " KD
           CLOSE KF
           EXIT PROGRAM.
       END PROGRAM RKLINN.
       END PROGRAM RKLOUT.
