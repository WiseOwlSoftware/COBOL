      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-sd-close-lock
      *> rules: [2002-SR-13.3.5.2-3]
      *> portable: unverified
      *>---
      *> §2002:13.3.5.2 SR3 - "File-name-1 shall not be specified in an
      *> input-output statement." S is the file-name of an SD entry;
      *> the statement "CLOSE S WITH LOCK" (CLOSE ... WITH LOCK, a CLOSE form of 2002 (§2002:14.8.6.1)) is one of the
      *> input-output statements §2002:9.1.12 names, so the case is
      *> refused at 2002 (COBOL1692). Why it can fail: the statement is
      *> accepted against the sort file, or another code is reported.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SD01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "g2sd01.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD  S.
       01  S-REC.
           05 S-KEY PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           CLOSE S WITH LOCK.
           DISPLAY "COMPILED".
           STOP RUN.
       END PROGRAM G2SD01.
      *>--- test
      *> id: g2-sd-delete
      *> rules: [2002-SR-13.3.5.2-3]
      *> portable: unverified
      *>---
      *> §2002:13.3.5.2 SR3 - "File-name-1 shall not be specified in an
      *> input-output statement." S is the file-name of an SD entry;
      *> the statement "DELETE S RECORD" (DELETE) is one of the
      *> input-output statements §2002:9.1.12 names, so the case is
      *> refused at 2002 (COBOL1692). Why it can fail: the statement is
      *> accepted against the sort file, or another code is reported.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SD04.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "g2sd04.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD  S.
       01  S-REC.
           05 S-KEY PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           DELETE S RECORD.
           DISPLAY "COMPILED".
           STOP RUN.
       END PROGRAM G2SD04.
      *>--- test
      *> id: g2-sd-open
      *> rules: [2002-SR-13.3.5.2-3]
      *> portable: unverified
      *>---
      *> §2002:13.3.5.2 SR3 - "File-name-1 shall not be specified in an
      *> input-output statement." S is the file-name of an SD entry;
      *> the statement "OPEN INPUT S" (OPEN) is one of the
      *> input-output statements §2002:9.1.12 names, so the case is
      *> refused at 2002 (COBOL1692). Why it can fail: the statement is
      *> accepted against the sort file, or another code is reported.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SD02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "g2sd02.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD  S.
       01  S-REC.
           05 S-KEY PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT S.
           DISPLAY "COMPILED".
           STOP RUN.
       END PROGRAM G2SD02.
      *>--- test
      *> id: g2-sd-read
      *> rules: [2002-SR-13.3.5.2-3]
      *> portable: unverified
      *>---
      *> §2002:13.3.5.2 SR3 - "File-name-1 shall not be specified in an
      *> input-output statement." S is the file-name of an SD entry;
      *> the statement "READ S" (READ) is one of the
      *> input-output statements §2002:9.1.12 names, so the case is
      *> refused at 2002 (COBOL1692). Why it can fail: the statement is
      *> accepted against the sort file, or another code is reported.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SD03.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "g2sd03.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD  S.
       01  S-REC.
           05 S-KEY PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           READ S.
           DISPLAY "COMPILED".
           STOP RUN.
       END PROGRAM G2SD03.
      *>--- test
      *> id: g2-sd-start
      *> rules: [2002-SR-13.3.5.2-3]
      *> portable: unverified
      *>---
      *> §2002:13.3.5.2 SR3 - "File-name-1 shall not be specified in an
      *> input-output statement." S is the file-name of an SD entry;
      *> the statement "START S" (START) is one of the
      *> input-output statements §2002:9.1.12 names, so the case is
      *> refused at 2002 (COBOL1692). Why it can fail: the statement is
      *> accepted against the sort file, or another code is reported.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SD05.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "g2sd05.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD  S.
       01  S-REC.
           05 S-KEY PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           START S.
           DISPLAY "COMPILED".
           STOP RUN.
       END PROGRAM G2SD05.
      *>--- test
      *> id: g2-sd-unlock
      *> rules: [2002-SR-13.3.5.2-3]
      *> portable: unverified
      *>---
      *> §2002:13.3.5.2 SR3 - "File-name-1 shall not be specified in an
      *> input-output statement." S is the file-name of an SD entry;
      *> the statement "UNLOCK S" (UNLOCK) is one of the
      *> input-output statements §2002:9.1.12 names, so the case is
      *> refused at 2002 (COBOL1692). Why it can fail: the statement is
      *> accepted against the sort file, or another code is reported.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SD06.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "g2sd06.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD  S.
       01  S-REC.
           05 S-KEY PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           UNLOCK S.
           DISPLAY "COMPILED".
           STOP RUN.
       END PROGRAM G2SD06.
      *>--- test
      *> id: pb6488-s2-sd-in-io-2002
      *> rules: [2002-SR-13.3.5.2-3]
      *> portable: unverified
      *>---
      *> PB6488 S2: the 2002 counterpart of g2-sd-close-lock, the same program. At --std 2002 the message cites this
      *> edition's own clause (checked with cite.py --check in §2002), never the §2023 one.
      *> §2002:13.3.5.2 SR3 - "File-name-1 shall not be specified in an
      *> input-output statement." S is the file-name of an SD entry;
      *> the statement "CLOSE S WITH LOCK" (CLOSE ... WITH LOCK, a CLOSE form of 2002 (§2002:14.8.6.1)) is one of the
      *> input-output statements §2002:9.1.12 names, so the case is
      *> refused at 2002 (COBOL1692). Why it can fail: the statement is
      *> accepted against the sort file, or another code is reported.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6488S2SDINIO2002.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "g2sd01.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD  S.
       01  S-REC.
           05 S-KEY PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           CLOSE S WITH LOCK.
           DISPLAY "COMPILED".
           STOP RUN.
       END PROGRAM P6488S2SDINIO2002.
