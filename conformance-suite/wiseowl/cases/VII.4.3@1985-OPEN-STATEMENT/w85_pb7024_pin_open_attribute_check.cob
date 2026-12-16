      *>--- conformance-case
      *> id: w85_pb7024_pin_open_attribute_check
      *> rules: [1985-GR-VII.4.3.4-8]
      *> accept: [85, 2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7024: NOT PORTABLE. The row is implementor-only: "If
      *> during the execution of an OPEN statement a file attribute
      *> conflict condition occurs, the execution of the OPEN statement
      *> is unsuccessful. The implementor defines which of the fixed
      *> file attributes are validated during the execution of the OPEN
      *> statement" (§1985:VII.4.3.4 GR8). This test pins WiseOwl's own
      *> choice (docs/CONFORMANCE.md DOC-A.1-129): the validated set is
      *> what each organization's physical format records. A relative
      *> file records its organization and record size, so an OPEN
      *> through a relative description of another record size is
      *> unsuccessful with status 39, and an OPEN through a matching
      *> description succeeds. A sequential file of fixed-length records
      *> is plain bytes and records nothing, so a sequential description
      *> of any record size opens any file (00), the relative file
      *> included; but a relative description cannot read plain bytes
      *> as a relative store, so it opens the sequential file with 39.
      *> Each file is created by OPEN OUTPUT, which fixes its
      *> attributes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85POAC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT R-MAKE ASSIGN TO "w85poac1.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS RM-ST.
           SELECT R-BIG ASSIGN TO "w85poac1.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS RB-ST.
           SELECT R-SEQ ASSIGN TO "w85poac1.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS RS-ST.
           SELECT R-SAME ASSIGN TO "w85poac1.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS RR-ST.
           SELECT S-MAKE ASSIGN TO "w85poac2.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS SM-ST.
           SELECT S-WIDE ASSIGN TO "w85poac2.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS SW-ST.
           SELECT S-REL ASSIGN TO "w85poac2.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS SR-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  R-MAKE.
       01  RM-REC PIC X(20).
       FD  R-BIG.
       01  RB-REC PIC X(40).
       FD  R-SEQ.
       01  RS-REC PIC X(20).
       FD  R-SAME.
       01  RR-REC PIC X(20).
       FD  S-MAKE.
       01  SM-REC PIC X(20).
       FD  S-WIDE.
       01  SW-REC PIC X(30).
       FD  S-REL.
       01  SR-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  RM-ST PIC XX.
       01  RB-ST PIC XX.
       01  RS-ST PIC XX.
       01  RR-ST PIC XX.
       01  SM-ST PIC XX.
       01  SW-ST PIC XX.
       01  SR-ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       IO-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON R-BIG R-SEQ
               S-WIDE S-REL.
       IO-ERR-P.
           EXIT.
       END DECLARATIVES.
       MAIN SECTION.
       P0.
           OPEN OUTPUT R-MAKE.
           MOVE "ALPHA" TO RM-REC.
           WRITE RM-REC INVALID KEY CONTINUE END-WRITE.
           CLOSE R-MAKE.
           DISPLAY "RELATIVE MAKE " RM-ST.
           OPEN INPUT R-BIG.
           DISPLAY "RELATIVE OTHER SIZE " RB-ST.
           IF RB-ST = "00" CLOSE R-BIG.
           OPEN INPUT R-SEQ.
           DISPLAY "RELATIVE AS SEQUENTIAL " RS-ST.
           IF RS-ST = "00" CLOSE R-SEQ.
           OPEN INPUT R-SAME.
           DISPLAY "RELATIVE SAME " RR-ST.
           IF RR-ST = "00" CLOSE R-SAME.
           OPEN OUTPUT S-MAKE.
           MOVE "BRAVO" TO SM-REC.
           WRITE SM-REC.
           CLOSE S-MAKE.
           DISPLAY "SEQUENTIAL MAKE " SM-ST.
           OPEN INPUT S-WIDE.
           DISPLAY "SEQUENTIAL WIDER " SW-ST.
           IF SW-ST = "00" CLOSE S-WIDE.
           OPEN INPUT S-REL.
           DISPLAY "SEQUENTIAL AS RELATIVE " SR-ST.
           IF SR-ST = "00" CLOSE S-REL.
           STOP RUN.
