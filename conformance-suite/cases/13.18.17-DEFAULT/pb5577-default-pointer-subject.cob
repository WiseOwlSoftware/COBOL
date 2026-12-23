      *>--- conformance-case
      *> id: pb5577-default-pointer-subject
      *> rules: [SR-13.18.17.3-1, 2014-SR-13.18.17.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.17.3 SR1 (ISO/IEC 1989:2002 §13.16.16.2 SR1):
      *> "The subject of the entry shall not be of class index, object, or
      *> pointer." A DEFAULT clause on a USAGE POINTER item is refused by
      *> name, COBOL9097 (kb/Work PB5577), whether or not a VALIDATE
      *> statement reaches the entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577DP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PTR-REC.
          05 PTR      USAGE POINTER DEFAULT NULL.
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE"
           STOP RUN.
