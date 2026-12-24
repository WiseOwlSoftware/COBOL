      *>--- conformance-case
      *> id: SR-13_4_6_3-4
      *> rules: [SR-13.4.6.3-4, 2014-SR-13.4.5.2-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.4.6.3 SR4 (§2014:13.4.5.2 SR4): a record of the SD
      *> stands in an input-output statement only after FROM or INTO.
      *> READ OUT-FILE INTO SORT-REC takes each record of the file into
      *> the record of the SD, which is released; WRITE OUT-REC FROM
      *> SORT-REC writes the sorted ones back.
      *> pb1291-sd-record-advancing has a refusal.
      *> Fails if one of the two places is refused, or if the record is
      *> not the operand: the lines then have other contents.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTFROM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
           SELECT OUT-FILE ASSIGN TO "SRTOUT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD OUT-FILE.
       01 OUT-REC PIC X(3).
       SD SORT-FILE.
       01 SORT-REC.
          05 SORT-KEY PIC 9(3).
       WORKING-STORAGE SECTION.
       01 WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT OUT-FILE
           MOVE "333" TO OUT-REC
           WRITE OUT-REC
           MOVE "111" TO OUT-REC
           WRITE OUT-REC
           MOVE "222" TO OUT-REC
           WRITE OUT-REC
           CLOSE OUT-FILE
           SORT SORT-FILE ON ASCENDING KEY SORT-KEY
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC
           MOVE "N" TO WS-EOF
           OPEN INPUT OUT-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ OUT-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY OUT-REC
               END-READ
           END-PERFORM
           CLOSE OUT-FILE
           STOP RUN.
       IN-PROC.
           OPEN INPUT OUT-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ OUT-FILE INTO SORT-REC
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END RELEASE SORT-REC
               END-READ
           END-PERFORM
           CLOSE OUT-FILE.
       OUT-PROC.
           MOVE "N" TO WS-EOF
           OPEN OUTPUT OUT-FILE
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SORT-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END WRITE OUT-REC FROM SORT-REC
               END-RETURN
           END-PERFORM
           CLOSE OUT-FILE.
