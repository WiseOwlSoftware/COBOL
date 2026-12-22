      *>--- conformance-case
      *> id: 2002-SR-13_16_25_2-3-2
      *> rules: [2002-SR-13.16.25.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.25.2 SR3, §2002:9.1.5: a contained program
      *> describes the external file in its own file description
      *> entry and does input-output on it: the file connector is the
      *> one the containing program opened.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "XFDAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL.
       01  XR PIC X(4).
       PROCEDURE DIVISION.
           OPEN OUTPUT XF
           CALL "INX"
           CLOSE XF
           OPEN INPUT XF
           READ XF AT END DISPLAY "EOF" NOT AT END DISPLAY XR
           END-READ
           CLOSE XF
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "XFDAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL.
       01  XR PIC X(4).
       PROCEDURE DIVISION.
           MOVE "INXW" TO XR
           WRITE XR
           EXIT PROGRAM.
       END PROGRAM INX.
       END PROGRAM OUTX.
