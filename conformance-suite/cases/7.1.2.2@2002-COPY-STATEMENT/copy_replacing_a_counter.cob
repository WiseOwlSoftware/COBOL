      *>--- conformance-case
      *> id: copy_replacing_a_counter
      *> rules: [2002-SR-7.1.2.2-9, 2014-SR-7.2.2.2-9]
      *> accept: [2002, 2014]
      *> files: [CPYCNTR.cpy]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:7.1.2.2 SR9 (§2014:7.2.2.2 SR9): "Text-1 and text-2
      *> shall be one of the following formats of identifiers: ...
      *> qualified-linage-counter, or qualified-report-counter."
      *> The library text compares each counter with a value that only
      *> the item that replaces it has: M1 is 77, M2 is 88, and neither
      *> the file nor the report is ever open.
      *> Fails if text-1 is refused, or if it does not match the
      *> library text.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYCNTRP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LFILE ASSIGN TO "cpycntr1.dat".
           SELECT RFILE ASSIGN TO "cpycntr2.dat".
       DATA DIVISION.
       FILE SECTION.
       FD LFILE LINAGE IS 10 LINES.
       01 LF-R PIC X(5).
       FD RFILE REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 M1 PIC 99 VALUE 77.
       01 M2 PIC 99 VALUE 88.
       REPORT SECTION.
       RD R1 PAGE LIMIT IS 20 LINES.
       01 D1 TYPE IS DETAIL.
          02 LINE NUMBER IS PLUS 1.
             03 COLUMN NUMBER IS 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       MAIN-P.
           COPY CPYCNTR REPLACING LINAGE-COUNTER OF LFILE BY M1
                                  LINE-COUNTER OF R1 BY M2.
           DISPLAY "END".
           STOP RUN.
