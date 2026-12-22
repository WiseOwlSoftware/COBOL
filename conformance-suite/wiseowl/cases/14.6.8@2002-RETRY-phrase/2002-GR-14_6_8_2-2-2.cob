      *>--- conformance-case
      *> id: 2002-GR-14_6_8_2-2-2
      *> rules: [2002-GR-14.6.8.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:14.6.8.2 GR2 with docs/CONFORMANCE.md DOC-A.1-166 (maximum
      *> meaningful value 0): RETRY FOR 30 SECONDS is clamped to a
      *> zero-length period, so a conflicting OPEN fails at once with 61.
      *> A compiler that waited the 30 seconds displays SLOW.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETRYSEC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "retrysec.dat"
               ORGANIZATION SEQUENTIAL FILE STATUS ST.
           SELECT F2 ASSIGN TO "retrysec.dat"
               ORGANIZATION SEQUENTIAL FILE STATUS ST.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(4).
       FD F2.
       01 R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       01 T0.
          05 H0 PIC 99.
          05 M0 PIC 99.
          05 S0 PIC 99V99.
       01 T1.
          05 H1 PIC 99.
          05 M1 PIC 99.
          05 S1 PIC 99V99.
       01 EL PIC S9(7)V99.
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           WRITE R1 FROM "AAAA"
           CLOSE F1
           OPEN I-O SHARING WITH NO OTHER F1
           DISPLAY "FIRST=" ST
           ACCEPT T0 FROM TIME
           OPEN INPUT RETRY FOR 30 SECONDS F2
           ACCEPT T1 FROM TIME
           DISPLAY "SECOND=" ST
           COMPUTE EL = (H1 * 3600 + M1 * 60 + S1)
                      - (H0 * 3600 + M0 * 60 + S0)
           IF EL < 0 ADD 86400 TO EL END-IF
           IF EL < 20
              DISPLAY "FAST"
           ELSE
              DISPLAY "SLOW"
           END-IF
           CLOSE F1
           STOP RUN.
