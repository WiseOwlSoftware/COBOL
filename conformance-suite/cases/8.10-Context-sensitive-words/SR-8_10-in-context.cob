      *>--- conformance-case
      *> id: SR-8_10-in-context
      *> rules: [SR-8.10-T1.2, SR-8.10-T1.10, SR-8.10-T1.14,
      *>     SR-8.10-T1.20, SR-8.10-T1.22, SR-8.10-T2.6, SR-8.10-T3.12]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.10. A data item named as a context-sensitive word
      *> stands beside that keyword. An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTXIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 HEX PIC X(4) VALUE "3132".
       01 ANUM PIC X(2) VALUE "12".
       01 BYTE PIC X(2) VALUE "12".
       01 BACKWARD PIC X(4) VALUE "ABAB".
       01 N PIC 9 VALUE 0.
       01 NE PIC 9.
       01 SECONDS PIC 9 VALUE 0.
       01 CURRENT PIC X(5) VALUE "CTXIN".
       PROCEDURE DIVISION.
       MAIN.
      *> argument-1 is the data item, the later words are keywords
           DISPLAY "1 " FUNCTION CONVERT(HEX HEX ANUM)
           DISPLAY "2 " FUNCTION CONVERT(ANUM ANUM ANUM HEX)
           DISPLAY "3 " FUNCTION CONVERT(BYTE ANUM NAT HEX)
           INSPECT BACKWARD BACKWARD REPLACING FIRST "A" BY "Z"
           DISPLAY "4 " BACKWARD
           CONTINUE AFTER SECONDS SECONDS
           DISPLAY "5"
           IF FUNCTION TRIM(FUNCTION MODULE-NAME(CURRENT)) = CURRENT
               DISPLAY "6" END-IF
           STOP RUN.
