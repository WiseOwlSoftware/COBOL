      *>--- conformance-case
      *> id: entries_of_the_section_in_any_order_linkage
      *> rules: [2002-FMT-13.6.1, 2002-FMT-13.1.1, 2014-FMT-13.7.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:13.6.1: 77-level entries, constant entries and
      *> record description entries, in any order. The contained
      *> program has a record first, a constant, a 77 item of that
      *> length, and a record; the caller passes three arguments
      *> and shows what came back.
      *> Fails if an order is refused or if a parameter is matched
      *> with another argument.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LSECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A1 PIC X(3) VALUE "ONE".
       01  A2 PIC X(3) VALUE "TWO".
       01  A3 PIC X(3) VALUE "TRE".
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "LSECTI" USING A1 A2 A3
           DISPLAY A1 " " A2 " " A3
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LSECTI.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P1.
           05  P1-A PIC X.
           05  P1-B PIC X(2).
       01  LEN CONSTANT AS 3.
       77  P2 PIC X(LEN).
       01  P3.
           05  P3-A PIC X(LEN).
       PROCEDURE DIVISION USING P1 P2 P3.
       SUB-PARA.
           DISPLAY P1-B P2 P3-A
           MOVE "X" TO P1-A
           MOVE "Y" TO P2
           MOVE "Z" TO P3
           EXIT PROGRAM.
       END PROGRAM LSECTI.
       END PROGRAM LSECT.
