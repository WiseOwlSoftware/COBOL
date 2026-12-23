      *>--- conformance-case
      *> id: files_9_1_3-p3
      *> rules: [GR-9.1.3-p3, GR-8.6.3-p1, GR-8.6.3-p3, GR-8.6.3-p7]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:9.1.3 (Files): a file connector is internal or external.
      *> The DISPLAY lines of its .out are what that requires of this
      *> program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERPX3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXTFILE ASSIGN TO "EXTFDAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  EXTFILE IS EXTERNAL.
       01  OUT-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
           OPEN OUTPUT EXTFILE
           MOVE "REC-1" TO OUT-REC
           WRITE OUT-REC
           CALL "INNERPX3"
           CLOSE EXTFILE
           OPEN INPUT EXTFILE
           PERFORM UNTIL EOF-FLAG = "Y"
               READ EXTFILE
                   AT END
                       MOVE "Y" TO EOF-FLAG
                   NOT AT END
                       DISPLAY OUT-REC
               END-READ
           END-PERFORM
           CLOSE EXTFILE
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERPX3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXTFILE ASSIGN TO "EXTFDAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  EXTFILE IS EXTERNAL.
       01  IN-REC PIC X(5).
       PROCEDURE DIVISION.
           MOVE "REC-2" TO IN-REC
           WRITE IN-REC
           GOBACK.
       END PROGRAM INNERPX3.
       END PROGRAM OUTERPX3.
