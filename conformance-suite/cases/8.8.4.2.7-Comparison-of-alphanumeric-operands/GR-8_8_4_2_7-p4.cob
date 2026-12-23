      *>--- conformance-case
      *> id: GR-8_8_4_2_7-p4
      *> rules: [GR-8.8.4.2.7-p4]
      *> accept: {from: 2023}
      *> requires: [A.4.5, A.4.9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.4.2.7. Comparison by the locale with trailing spaces.
      *> An output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCCMP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. PC1
           PROGRAM COLLATING SEQUENCE
           FOR ALPHANUMERIC IS LOC-A.
       SPECIAL-NAMES.
           ALPHABET LOC-A FOR ALPHANUMERIC
           IS LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(6) VALUE "AB".
       01 B PIC X(2) VALUE "AB".
       01 S PIC X(4) VALUE SPACES.
       01 D PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       MAIN.
           IF A = B
               DISPLAY "T1=EQ" ELSE DISPLAY "T1=NE" END-IF.
           IF S = " "
               DISPLAY "T2=EQ" ELSE DISPLAY "T2=NE" END-IF.
           SET SIZE OF D TO 0.
           IF D = S
               DISPLAY "T3=EQ" ELSE DISPLAY "T3=NE" END-IF.
           IF S > D
               DISPLAY "T4=GT" ELSE DISPLAY "T4=NG" END-IF.
           STOP RUN.
