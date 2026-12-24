      *>--- conformance-case
      *> id: GR-8_8_4_2_11-p1
      *> rules: [GR-8.8.4.2.11-p1]
      *> accept: {from: 2023}
      *> requires: [A.4.5, A.4.9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.8.4.2.11. Locale-based comparison of operands. An
      *> output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCCMP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. PC1
           PROGRAM COLLATING SEQUENCE
           FOR NATIONAL IS LOC-A.
       SPECIAL-NAMES.
           ALPHABET LOC-A FOR NATIONAL
           IS LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC N(6) VALUE N"AB".
       01 B PIC N(2) VALUE N"AB".
       01 S PIC N(4) VALUE SPACES.
       01 D PIC N DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       MAIN.
           IF A = B
               DISPLAY "T1=EQ" ELSE DISPLAY "T1=NE" END-IF.
           IF S = N" "
               DISPLAY "T2=EQ" ELSE DISPLAY "T2=NE" END-IF.
           SET SIZE OF D TO 0.
           IF D = S
               DISPLAY "T3=EQ" ELSE DISPLAY "T3=NE" END-IF.
           IF S > D
               DISPLAY "T4=GT" ELSE DISPLAY "T4=NG" END-IF.
           STOP RUN.
